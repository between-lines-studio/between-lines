# Floor 1: Guest Area, room layout

| Detail | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_01_guest_area.tscn` |
| Room shell and lighting | `room_shell_lounge.tscn` (`RoomShellLounge`), `lighting_golden.tscn` (`LightingGolden`), `PreviewCamera` |
| Floor manager | the Director (`director.tscn`, node `Director` at the floor root, scale 1.34 like Pip and the player, `seated` and `using_computer` on) types at a laptop in their own cubicle at (4.1, 0.12, -3.45), facing the camera. The player cannot walk through the Director, who has no part in the challenges. The cubicle is `Props/DirectorCubicle` at (4.1, 0, -2.75), scale 1.5, unchanged by revision 9: `Desk`, `Chair`, `PartitionBack`, `PartitionSide` (window side; the side facing registration is open), `FileFolder` and `Laptop` |
| Player | the Operations Manager (`operations_manager.tscn`, node `OperationsManager` at the floor root) starts at the lift landing (-6.2, 0, 0.5), scale 1.34, `walk_speed` 1.55 and `collide_with_world` on, the same as floor 2, so the shell walls, the lounge planters and the props stop it |
| Coworker | Pip (`pip.tscn`, node `Pip` at the floor root) hosts registration from (-5.2, 0, -1.3), beside the sage end of the station and off the way in. Scale 1.34 like the player, facing the camera with the scene's small 0.1 m stroll. No collision and no part in the challenges |
| Theme | `features/world/resources/office/themes/floor_01_guest_area.tres` (walls cream #e8ddc8, tiles warm terracotta, trim sage #789278) |
| Concept | Variables and assignment |
| Revision 12 (2026-12-26) | **Built, and replaces what earlier revisions say about C3.** One chair shows at the start and the player sets out up to eight. `VisitorChair1`-`4` keep their places; `5` and `6` extend the two rows at (±1.05, 0, 0.9); `7` and `8` face front beside the side table at (±0.54, 0, -0.67), all local to `Seating`. `2`-`8` are hidden, without collision, until placed. A chair never lands within 0.8 m of the player: the next free spot is used. The rug is 1.18 times deeper, at (0, 0, 0.15), to hold the longer rows |
| Revision 11 (2026-12-26) | **Built, and replaces what revision 10 says about loose pieces.** One `BadgeToken` at (0, 0.60, -0.285) and one `VisitorToken` at (0, 0.60, 0.50), local to `TokenSupply`, replace the six pieces. Each is an endless supply (`endless_supply` metadata). Placed pieces fill the three drop spots, then stack up to three deep; after nine only the number goes up. A `CountPlate` on each holder shows how many it holds. Each supply has thin `Body` panels, 0.02 × 0.5 × 0.20 at (±0.285, -0.32, 0); the badge has only the east one. The selection table below is from revision 10 |
| Status | **Revision 10 is built** (2026-12-26, the user's changes to revision 9): the card holder and the sign-in cards are gone, and the registration screen itself does the C1 check; a badge stand and a sign-in sheet replace the two lettered paper trays; badges and stickers lie in straight rows in front of their own holder. This spec describes revision 10. **Revision 9 was approved and built** the same day. The user approved it with two changes: the trolley stands 0.05 m nearer the camera, so the right lift door leaves 0.82 m, and the supply sign-in cards were unsigned. The request was: "mix of both 2 and 3, registration and tokens should be near the lift and the trolley should block the left door of elevator. the badges should be near the registration counter". It keeps the registration station, replaces revision 8's layout, and turns the guest tokens into sign-in cards. "Revision 9 build" lists the changes. Earlier revisions: Revision 3 added a physical spot for every challenge step: three empty drop trays and a lettered token supply on a table in front of the counter. Revision 4 (after the revision-3 review) adds a letter to each tray, gives the C2, C4 and C1 drop positions, and removes the staff-side forms. Revision 5 gives each token kind its own recognisable model in place of `number_token`: a standing paper-doll guest figure (`guest_token`), a flat ID badge (`badge_token`) and a flat round "hello" visitor sticker (`visitor_token`). Revision 6 (the user's choice) makes the visitor sticker a speech bubble printed "HI", and moves the sticker column to local x 0.355. |
| Test | `features/world/tests/unit/objects/test_floor_01_props.gd` checks counts, positions, labels, the lift gap and collisions. `features/world/tests/unit/test_room_concept_actions.gd` covers the interactions |

## Story

**Opening Day: you squeeze out past a stuck delivery trolley, and the first thing in front of you is a registration counter whose screen is still blank; you bring it to life, put out the badges, check the chairs and sign the first visitor in.**

It is opening morning at ByteWorks and the player's first day as Operations Manager. The full story and dialogue are in `floor-challenge-guide.md`, Floor 1. The room supports it like this:

| Who, in order | What they do | What the room gives them |
| --- | --- | --- |
| 1. The player | steps out of the right lift door, finds the register blank, sets the guest count to zero (C1) | the station starts 2.5 m inside the lift: the first thing they meet |
| 2. Pip, hosting registration | sends the player to the screen, then asks for badges and the visitor sticker | Pip at (-5.2, 0, -1.3) stands beside the station, clear of the 1.5 m routes |
| 3. The Director, in the back-right cubicle | watches the opening, checks the chairs (C3) | the cubicle looks across the open back of the room to registration, and forward to the lounge |
| 4. The first visitor, from the lift | signs in, gets a badge and a sticker, sits down (C4) | one counter does all of it, then 1.5 m routes lead to the lounge |

**Why the station stands at (-3.15, 0, -0.95):** guests sign themselves in before they meet anyone, so registration comes first. The screen side faces the camera, and the second counter turns the corner toward the player, so the two form an open pocket facing the lift. The count stays in the camera view wherever the player works.

Everything handed out sits on the second counter, in two matching sets. Each has its holder at the back and one straight row of its own pieces in front: the badge stand and its badges, then the sign-in sheet and its visitor stickers.

## Challenge walkthrough

Each step of the floor-1 challenges, as the player does it, and the physical spot it uses. The badge stand and the sign-in sheet start empty, and all tokens start on the hand-out counter, so no challenge looks solved before the player acts. This is interior layout only; the puzzle code that moves tokens and sets the counter is not part of this spec.

| Challenge | Step | Object or spot | World position | Starting state |
| --- | --- | --- | --- | --- |
| all | pick up a token | `TokenSupply`, on the hand-out counter: three badges in front of the badge stand, three visitor stickers in front of the sign-in sheet | x -1.79, -1.53, -1.28, y 0.90; badges z -0.60, stickers z 0.58 | 3 badges, 3 visitor stickers |
| C1 `guests = 0` | use the registration screen with empty hands | `Register/GuestTray`, the registration monitor headed "REGISTRATION" | (-2.85, 0.90, -0.95), on the station desk | screen on, count blank ("--"). Using it turns the count to "0": a blank is not a count, zero is |
| C1-C4 | "check the counter", "compare the displayed count" | `Register/NumericCounter`, the count module built into the right half of the registration screen, beside the word "COUNT". It is the room's only number display | (-2.40, 1.28, -0.88) | "--", then the current count: 0 guests, 2 badges, 4 chairs, 1 visitor |
| C2 `badges = 2` | "place two badge tokens by the counter" | `Reception/BadgeTray`, the badge stand at the back of the hand-out counter; badges hang on its hooks | (-1.53, 0.90, -1.10) | three empty hooks |
| C3 `chairs = 4` | "count four visitor chairs" | `Seating/VisitorChair1`-`4`, two facing pairs on the rug | x 1.03 and 4.18; z -0.05 and 0.85 | 4 chairs; nothing else looks like a visitor chair |
| C4 `visitors = 1` | "place one visitor token" | `Reception/VisitorTray`, the sign-in sheet, a clipboard with three dashed circles for stickers | (-1.53, 0.90, 0.13) | three empty circles |

The screen faces the camera (+Z) and is tilted back 30° toward it. In play (`FloorEntry` and `FloorSessionRuntime`) the camera follows the player at 11.5 m but is held inside the room, and **C** gives a 21.4 m overview. The count is in view and unobstructed from every place the player works. It is covered only while the task panel is open and the player is at the chairs.

**Accent colour:** sage green #789278 (the theme's `theme_trim`). It appears on the right in the lounge (rug field, lamp shade, side-table top) and on the left on the two registration desks, whose sage ends face away from each other; the badge stand stands on one.

## Sources

| Guide | What it asks for |
| --- | --- |
| `floor-asset-guide.md`, floor 1 row | ENV-01 (shell modules), ENV-02 (standard office door and frame), FUR-01 (desk and counter), FUR-02 (visitor and office chairs), PRP-01 (tokens), UI-01 (board), UI-02 (counter display). Material variant: warm desk and chair finishes. The register is a shared board with a Godot label. OBS-02 trolley by the entrance |
| `floor-challenge-guide.md`, Floor 1 | Objective: open the visitor register and welcome the first guests. Props: registration screen with a counter, badge stand, sign-in sheet, badges, visitor stickers, chairs. Obstacle: a delivery trolley blocks the left lift door; the player enters through the right door |
| C1 Guided `guests = 0` | the player uses the registration screen; the count goes from blank to 0 |
| C2 Act `badges = 2` | two badge tokens are placed by the counter |
| C3 Act `chairs = 4` | set out four visitor chairs from the one on show (eight at most); no decor looks like a chair |
| C4 Explain `visitors = 1` | one visitor token is placed |
| `interior-style-guide.md` | rules R1-R10, decor kit (rug, low table, side table, floor lamp, paper stack and tray, boxes), score 4 or more on every rule |

## Room measurements

From `tools/world/measure_room.gd -- 1` and `measure_objects.gd`. Metres; +Y is up, -Z is the back wall, +Z faces the preview camera.

| Feature | Where |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45 |
| Floor height | the shell's floor tiles sit at y 0.008 (about 0.01; slab top 0). An earlier reading of 0.0425 came from an accidental editor offset on `RoomShellLounge/Floor` (y +0.033), since removed; the props test now fails if that offset returns. The rug (top 0.037 at scale 1.5) shows above the tiles at y 0. Free-standing furniture stays at y 0 |
| Usable area | x -6.7 to 6.7, z -4.95 to 4.45 (inside the walls, pilasters and back wainscot; the props test uses the same box) |
| Front edge | open toward the camera: only `WallsLounge_FrontBase` (y up to 0.06) at z 4.45 |
| Main entrance | elevator in the left wall, two leaves: right (facing the lift) z 0.10 to 0.89, left z 0.90 to 1.69; 1.48 m clear between the jambs;, opening z 0.1 to 1.7 at x -6.8 (doors y 0 to 2.15, threshold x -7.15 to -6.81). Call plate on the wall at z 1.95 to 2.15, y 1.02 to 1.38 |
| Left wall gaps | **both are windows, not doors.** Rear gap z -1.3 to -0.5 (`LeftRear_Segment00` ends at -1.3, `Segment01` starts at -0.5): a solid `WindowBase00` from y 0 to 1.10, sill at 1.06 to 1.14, a hinged casement sash y 1.14 to 5.04. Front gap z 2.8 to 3.6: base to y 1.10, glass y 1.10 to 6.40 |
| Right wall | a framed glass wall z -3.85 to 3.45 on a 1.0 m base (sill y 1.00 to 1.08); solid end segments z -5.2 to -3.85 and 3.45 to 4.25 |
| Back wall | 4 high windows (glass y 5.70 to 7.00) at x -6.2 to -5.0, -4.6 to -3.4, 3.4 to 4.6, 5.0 to 6.2; pilasters at x -6.75, -3.1, 3.1, 6.75 |
| Side door | none, and the story no longer needs one. Apart from the elevator, every wall gap is a window |
| Back-wall decor | floor board x -2.15 to 2.15, y 1.73 to 4.28; company sign y 4.72 to 5.28; department banner x -6.2 to -3.8, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; chapter emblem x 4.20 to 5.64, y 2.28 to 3.72 |
| Sconces | back x ±3.1 (y 2.6 to 3.05); left wall z -1.7 to -1.5; right wall z -4.17 to -3.94 and 3.55 to 3.78 |
| Planters (pots, with leaf spread) | back left: corner fern x -6.84 to -5.95, z -4.94 to -4.11; bowl x -5.23 to -4.36, z -4.81 to -4.05; bush and trail x -3.56 to -2.41, z -4.94 to -4.06. Back right: snake x 2.67 to 3.21, z -4.94 to -4.43; bush x 5.04 to 5.95, z -5.03 to -4.29; fig x 5.66 to 6.69, z -4.94 to -3.99 (3.28 m tall). Right wall, all from x 5.65 to 6.72: trail z -4.06 to -3.40, tall bush z -2.84 to -1.85, snake z -1.36 to -0.80, bush z -0.85 to 0.13, trail z -0.22 to 0.37, angled z 1.18 to 2.75, small z 2.65 to 3.27, upright z 3.17 to 4.03. Left: snake x -6.78 to -6.42, z -0.48 to -0.12; trail x -6.84 to -6.23, z 2.65 to 3.24; palm x -6.84 to -5.18, z 2.50 to 4.19 (fronds from y 1.84) |
| Living wall | left wall, x -6.87 to -6.62, z -5.02 to -2.80, y 0.32 to 3.13 |
| Preview camera | at (0, 18.99, 9.9), pitched 60° down, fov 40°. A sight line to the floor board's bottom edge climbs 1.16 m per metre toward the camera (2.3 m at z -3, 5.2 m at z -2.5 for the emblem and banner), so nothing under 2.8 m in front of z -4 hides the back-wall decor |

### Object sizes

Native sizes from `measure_objects.gd`. Floor 1 places every group at **scale 1.5** (see Decisions), so the second column is what stands in the room.

| Model | Native w × h × d | At 1.5 | Notes |
| --- | --- | --- | --- |
| `office_desk` | 1.46 × 0.90 × 0.74 | 2.19 × 1.34 × 1.11 | raised counter ledge on +Z: local x ±0.73, y 0.61 to 0.89, z 0.09 to 0.41; desk top y 0.63, z -0.33 to 0.09; counter anchor (0, 0.8825, 0.25) |
| `office_chair` | 0.57 × 0.80 × 0.52 | 0.86 × 1.21 × 0.78 | teal seat on castors, backrest on -Z |
| `visitor_chair` | 0.48 × 0.79 × 0.50 | 0.72 × 1.18 × 0.75 | terracotta seat, backrest on -Z |
| `display_board` | 1.22 × 1.86 × 0.52 | 1.83 × 2.80 × 0.78 | label anchor y 1.06 |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32 | |
| `number_token` | 0.17 × 0.17 × 0.03 | 0.26 × 0.26 × 0.05 | no longer used on floor 1 (revision 5); kept in the kit for other floors |
| `guest_token` (sign-in card) | 0.10 × 0.131 × 0.113 | 0.15 × 0.20 × 0.17 | not used on floor 1 since revision 10 |
| `badge_token` | 0.13 × 0.02 × 0.20 (redesign, same size) | 0.195 × 0.03 × 0.30 | flat ID card, clip toward -Z; height is at the clip |
| `visitor_token` (redesign) | 0.139 × 0.020 × 0.139 | 0.21 × 0.03 × 0.21 | flat round sticker with a tick and a peeling edge |
| `office_trolley` | 0.56 × 0.94 × 1.00 | 0.84 × 1.41 × 1.50 | handle on -Z |
| `paper_tray` | 0.33 × 0.08 × 0.27 | 0.50 × 0.12 × 0.40 | contents anchor y 0.02 |
| `paper_stack` | 0.23 × 0.05 × 0.19 | 0.35 × 0.08 × 0.29 | |
| `cardboard_box` | 0.48 × 0.36 × 0.38 | 0.72 × 0.54 × 0.57 | yellow tape (`paper_highlight` #f5c842) |
| `registration_desk` (built) | 1.60 × 0.60 × 0.56 | 2.40 × 0.90 × 0.84 | flat top at y 0.60 |
| `registration_monitor` (built) | 1.16 × 0.62 × 0.37 | 1.74 × 0.93 × 0.56 | screen tilted back 30°; top at y 1.82 m in the room |
| `registration_counter` (built) | 0.42 × 0.27 × 0.17 | 0.63 × 0.41 × 0.26 | count module, same tilt |
| `registration_card_holder` | 0.36 × 0.09 × 0.24 | 0.54 × 0.14 × 0.36 | model only, not used since revision 10; it has no object scene |
| `badge_stand` (built) | 0.48 × 0.205 × 0.29 | 0.72 × 0.31 × 0.44 | board tilted 45°, three hooks |
| `visitor_sheet` (built) | 0.48 × 0.122 × 0.29 | 0.72 × 0.18 × 0.43 | clipboard tilted 17°, three dashed circles |

## Top-down plan

One character is 0.25 m. x runs from -7.15 (left) to 7.15 (right), and each row's z is printed on the right. Back wall at the top, camera side at the bottom. The numbered zones are described under Zones.

```text
####################FFFFFFFFFFFFFFFFFF####################  z -5.25
#vppp   ppp   ppppp                    ppp      pppppppp #  z -5.00
#vppp   ppp   ppppp                    ppp      pppppppp #  z -4.75
#vppp   ppp   ppppp                    ppp      pppppppp #  z -4.50
#vppp   ppp   ppppp                             pppppppp #  z -4.25
#v                                       QQQQQQQQQ  pppp g  z -4.00
#v                                       QQQQQQQQQ  pppp g  z -3.75
#v                                       QQQMGRQQQ  pppp g  z -3.50
#v                                       QQQQQQQQQ  pppp g  z -3.25
#v                                       QQQQQQQQQ  pppp g  z -3.00
#                                        QQQQQQQQQ  pppp g  z -2.75
#                                        QQQQQQQQQ  pppp g  z -2.50
#                                                   pppp g  z -2.25
#                                                   pppp g  z -2.00
#                                                   pppp g  z -1.75
w      PP                                           pppp g  z -1.50
w      PP  rrrMMMMCCCbbb                            pppp g  z -1.25
w          rrrMMMMCCCbbb       ~~~~~~~tt~~~~~**     pppp g  z -1.00
w          rrrMMMMCCCDDD       ~~~~~~~tt~~~~~**     pppp g  z -0.75
#pp                  aaa       VVV~~~~tt~~~~VVV     pppp g  z -0.50
#pp                  DDD       VVV~~~~~~~~~~VVV    ppppp g  z -0.25
E                    uuu       VVV~~~~~~~~~~VVV    ppppp g  z +0.00
E                    uuu       VVV~~~~~~~~~~VVV    ppppp g  z +0.25
E  oo                iii       VVV~~~~~~~~~~VVV    ppppp g  z +0.50
E                    DDD       VVV~~~~~~~~~~VVV    ppppp g  z +0.75
E TTTTTT             DDD       VVV~~~~~~~~~~VVV    ppppp g  z +1.00
E TTTTTT                       ~~~~~~~~~~~~~~~~    ppppp g  z +1.25
E TTTTTT                       ~~~~~~~~~~~~~~~~    ppppp g  z +1.50
# TTTTTTx                                          ppppp g  z +1.75
#     xxx                                          ppppp g  z +2.00
#     xxx                                          ppppp g  z +2.25
#pppp                    RRR                       ppppp g  z +2.50
wpppp                    RRR                       ppppp g  z +2.75
wpppp                    RRR                       ppppp g  z +3.00
wpppp                                              ppppp g  z +3.25
wpppp                                              ppppp #  z +3.50
#pppp                                              ppppp #  z +3.75
#                                                        #  z +4.00
==========================================================  z +4.25
```

| Mark | Meaning |
| --- | --- |
| `#` `=` | wall; open front edge toward the camera |
| `E` | elevator opening (main entrance), z 0.1 to 1.7 |
| `w` `g` | window in the left wall; glass wall on the right |
| `F` | floor board on the back wall (wall decor, x -2.15 to 2.15) |
| `p` `v` | shell planters; living wall |
| (blank) | clear floor: routes, turning circles, queueing and briefing space |
| `T` `x` | delivery trolley (OBS-02) across the left lift door; delivery box with its note |
| `r` `M` `C` | the registration station: sage end, registration screen (C1, UI-01), count module (UI-02) |
| `D` `b` `u` | hand-out counter, joined to the station in an L; the badge stand (C2) and the sign-in sheet (C4) |
| `a` `i` | on the hand-out counter: badges, visitor stickers (PRP-01) |
| `Q` `MGR` | the Director's cubicle; the Director at the laptop |
| `R` `P` `o` | run console (the shell's, moved by the floor); Pip; the player's start at the lift |
| `~` `V` `t` `*` | sage rug; four visitor chairs (FUR-02); side table with leaflets; floor lamp |

## Zones

| Zone | Job | Anchor | Contents | Footprint |
| --- | --- | --- | --- | --- |
| 1 Arrival | step out of the right lift door; holds the obstacle | the elevator | trolley across the left door, the delivery box behind it, open floor to the counter | x -6.7 to -4.4, z -0.5 to 2.5 |
| 2 Registration | C1, C2 and C4: sign in, take a badge, take a sticker, and the live count for every challenge | the station and hand-out counter, one L | screen with built-in count, badge stand, badges, sign-in sheet, stickers, Pip | x -5.4 to -1.1, z -1.5 to 1.0 |
| 3 Lounge | C3: four visitor chairs; the social heart | the sage rug, right of the middle | two facing pairs of chairs, side table with leaflets, lamp, and an open centre where a wheelchair user can wait with the group | x 0.6 to 4.6, z -1.1 to 1.8 |
| 4 Director's corner | watches registration and the chairs | the cubicle | unchanged | x 2.9 to 5.4, z -4.1 to -2.4 |

**What reception does now.** On floor 1 there is no separate reception desk. Its two jobs, handing out badges and signing visitors in, both belong at registration, so the desk becomes the second leg of that counter (the node keeps the name `Reception/OfficeDesk`). A desk left on its own would have had nothing to do. The story's own ending says it: "Reception's next", on floor 2.

**What the open floor is for.**

- **In front of the L and the lift (z 0 to 3):** arriving, queueing and turning.
- **Between the counter and the lounge, and past RUN:** the 1.5 m routes.
- **Back centre, under the lesson board (x -2.5 to 2.5, z -4 to -1.5):** the briefing space. It keeps the board readable and gives the Director a clear view of registration. No challenge goes there, and it is the largest unused area (see Routes).
- **Front edge (z above 3.3):** empty, so nothing stands between the camera and the furniture.

## Layout

Every group is scaled 1.5 (`Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, x, y, z)`). Group positions are world positions. Child positions and turns are local to the group (multiply positions by 1.5 for world offsets). "World" gives the resulting centre. Turns are about +Y, counter-clockwise seen from above: 90° turns a piece's +Z front toward +X, and -90° turns it toward -X.

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local position | World centre | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Register` (-3.15, 0, -0.95) | `RegistrationDesk` | `registration_desk.tscn` (built) | FUR-01 variant | carries the station; its sage end is an accent. **Not** in `interactive_objects` | (0, 0, 0) | (-3.15, 0, -0.95); x -4.35 to -1.95, z -1.37 to -0.53 | 0° | +Z | yes |
| | `GuestTray` | `registration_monitor.tscn` (built). Named `GuestTray` so the existing tray code runs the C1 check: using it with empty hands sets the count to 0. Its prompt reads "Registration". It must have no direct child named `Text` | UI-01 | C1 registration screen; its scene prints "REGISTRATION" and "COUNT" | (0.2, 0.6, 0) | (-2.85, 0.90, -0.95) | 0° | +Z, tilted back 30° | front panel only (see "How things are selected") |
| | `NumericCounter` | `registration_counter.tscn` (built). The node keeps its name, so the code writes to its `Text` | UI-02 | the live count, set into the screen. The floor scene sets `Text` to "--" | (0.5, 0.856, 0.044) | (-2.40, 1.28, -0.88) | 0° | +Z, tilted back 30° | no |
| `Reception` (-1.53, 0, -0.17) | `OfficeDesk` | `registration_desk.tscn` (second instance; replaces `office_desk`) | FUR-01 variant | the hand-out counter (C2, C4). 0.90 m high, so its top can be reached from a wheelchair. It meets the station's end at x -1.95 | (0, 0, 0) | (-1.53, 0, -0.17); x -1.95 to -1.11, z -1.37 to 1.03 | -90° (sage end to the back) | -X, into the pocket | yes |
| | `BadgeTray` | `badge_stand.tscn` | drop spot | C2: badges hang on its three hooks, "by the counter"; starts empty. Prompt "Badge Stand". Floor-owned child `Body` makes it selectable from the east | (0, 0.602, -0.62), on the sage end | (-1.53, 0.90, -1.10) | 0° | +Z, tilted back | one thin panel, east side |
| | `VisitorTray` | `visitor_sheet.tscn` | drop spot | C4: where the one visitor sticker goes; starts empty. Prompt "Sign-in Sheet". Floor-owned child `Body` | (0, 0.60, 0.20) | (-1.53, 0.90, 0.13) | 0° | +Z, tilted back | two thin panels |
| `TokenSupply` (-1.53, 0, -0.17) | `BadgeToken` | `badge_token.tscn` | PRP-01 | endless badge supply (C2 uses two), in front of the stand | (0, 0.60, -0.285) | (-1.53, 0.90, -0.60) | 0° | up | one thin panel, east side |
| | `VisitorToken` | `visitor_token.tscn` | PRP-01 | endless sticker supply (C4 uses one), in front of the sheet | (0, 0.60, 0.50) | (-1.53, 0.90, 0.58) | 0° | up | two thin panels |
| `Seating` (2.6, 0, 0.4) | `Rug` | `rug.tscn` | decor | lounge anchor; accent | (0, 0, 0) | (2.6, 0, 0.4); x 0.58 to 4.62, z -0.95 to 1.75 | 0° (long side along x) | - | no |
| | `VisitorChair1`, `VisitorChair2` | `visitor_chair.tscn` | FUR-02 | C3 counts these | (-1.05, 0, -0.3), (-1.05, 0, 0.3) | x 1.03; z -0.05, 0.85 | 90° | +X, into the group | yes |
| | `VisitorChair3`, `VisitorChair4` | `visitor_chair.tscn` | FUR-02 | C3 counts these | (1.05, 0, -0.3), (1.05, 0, 0.3) | x 4.18; z -0.05, 0.85 | -90° | -X, into the group | yes |
| | `SideTable` | `side_table.tscn` | decor | small shared table at the far end; replaces `LowTable`; accent | (0, 0, -0.65) | (2.6, 0, -0.58), top at y 0.60 | 0° | - | yes |
| | `LeafletStack1` | `paper_stack.tscn` | decor | guest leaflets (one stack; `LeafletStack2` goes) | (0, 0.4, -0.65) on the side table | (2.6, 0.60, -0.58) | 0° | - | no |
| | `FloorLamp` | `floor_lamp.tscn` | decor | marks the lounge's far corner; accent | (1.1, 0, -0.8) | (4.25, 0, -0.8) | 0° | - | yes |
| `Obstacle` (-5.9, 0, 1.40) | `OfficeTrolley` | `office_trolley.tscn` | OBS-02 | delivery trolley across the left lift door | (0, 0, 0) | (-5.9, 0, 1.40); x -6.68 to -5.18, z 0.98 to 1.82 | 90° | handle on -X, against the door | yes |
| | `DeliveryBox` | `cardboard_box.tscn` | decor | the rest of the delivery, set down beside the trolley, out of every route | (0.4, 0, 0.5) | (-5.3, 0, 2.15) | 0° | label on +Z | yes |
| | `DeliveryNote` | `paper_stack.tscn` | decor | delivery note on the box | (0.4, 0.35, 0.5) | (-5.3, 0.52, 2.15) | 0° | - | no |
| `RoomShellLounge` (existing instance) | `RunConsole` | set by the shell | the shell's RUN button | moved by the floor scene; the shell file is not edited | (-0.5, 0, 2.9) | x -0.84 to -0.16, z 2.58 to 3.22 | 0° | +Z | yes |

Removed: `Reception/OfficeChair`, `Reception/NumericCounter`, `Register/SideTable`, `TokenSupply/TokenTable`, `Seating/LowTable`, `Seating/LeafletStack2`.

ENV-01 comes from the room shell. ENV-02 (door) is not placed: the room has no doorway, and the story uses the lift.

Counted props: exactly 4 `VisitorChair`s. Tokens: 6 (3 badges, 3 visitor stickers), all on the hand-out counter at the start, none in a drop spot. No decor piece is a chair, stool, bench, badge or sticker.

**Token supply.** Three of each kind gives the player a real choice: two of three badges, one of three stickers. The holders and rows form two matching sets centred on the counter. Inside a set the row lies 0.13 m from its holder; the gap between the sets is 0.36 m. The end pieces of a row are picked directly; the middle one becomes selectable once an end one is taken (the middle sticker also from two small patches).

**Token designs (revision 9).** All three were redesigned to match the story. The node, scene and model names stay the same, and so do the footprints. The layout was checked with the built models.

| Kind | Variable | Model | What it is in the story | Shape | Rests |
| --- | --- | --- | --- | --- | --- |
| Badge | `badges` (C2) | `badge_token` | a staff-issued ID badge, put out before people arrive | a flat **rectangle** with a clip and a photo | flat, face up |
| Visitor | `visitors` (C4) | `visitor_token` | the sticker the first visitor wears | a flat **round peel-off sticker** with one large mark, no clip and no photo | flat, face up |

The shapes alone must tell the three apart; colour is only a second cue (colour-blind safe). At the overview camera a token is 15 to 25 px, so the silhouette and one large mark carry it.

**No letters.** The "B" and "V" of revisions 4 to 9 are gone: the stand shows badge-shaped outlines under hooks and the sheet shows sticker circles, so each holder explains itself.

**Drop positions.** Placed tokens follow the `DropSpot1`-`3` nodes in the holder's scene, position and tilt; `_snap_token_into_tray` in `room_concept_actions.gd` reads them. A returned token goes back to its original pose.

| Challenge | Holder | Local positions | Tilt |
| --- | --- | --- | --- |
| C1 `guests = 0` | none: the screen takes no tokens on this floor | - | - |
| C2 `badges = 2` | `Reception/BadgeTray` | (-0.15, 0.1085, 0.0505), (0, 0.1085, 0.0505), (0.15, 0.1085, 0.0505) | 45° |
| C4 `visitors = 1` | `Reception/VisitorTray` | (-0.151, 0.047, 0.0582), (0, 0.047, 0.0582), (0.151, 0.047, 0.0582) | 17° |

The rug lies at y 0; its top (0.037) is above the floor tiles (y 0.008), so it shows. The pieces on it (the four visitor chairs, the side table and the lamp) stay at y 0, like all other furniture, and are not raised to the rug's top. Their feet sit under the rug surface, which reads as pile from the camera's distance of about 21 m. Keeping y 0 also leaves their collision boxes on the floor and lets the rug move or go without re-heighting anything.

**How things are selected.** The game first picks the interactive object whose collision the player faces, then the nearest one within 0.5 m, measured to its visible bounds, which include its floating prompt text. Two pieces of floor-scene or model collision make every target easy to pick, with no code change:

- **The screen** owns a thin front panel, 1.45 wide, across the station's front. Without it the count, which has a longer prompt, wins in front of the right half, and using the count does not do the C1 check.
- **The two holders** each own a `StaticBody3D` named `Body` with thin boxes, 0.02 × 0.5 × 0.30, at holder-local (±0.285, -0.32, 0), just outside the counter's long sides. The badge stand has only the east one, because the station desk fills its west side.

Along the front of the station, x -4.2 to -2.3 selects the screen; the count or `BadgeToken1` follows at the corner. Selection with 8 facing directions, in m² of floor from which each piece can be picked:

| Piece | From the pocket | From the east side |
| --- | --- | --- |
| `BadgeToken1` / `2` / `3` | 0.29 / 0.10 after 1 is taken / no | no / 0.78 after 3 is taken / 1.03 |
| Badge stand | no: the station desk is in the way | 0.62, and 0.83 from behind |
| `VisitorToken1` / `2` / `3` | 1.36 / 0.16, then 0.89 after 1 is taken / 0.05 | 0.05 / 0.16, then 0.90 after 3 is taken / 1.10 |
| Sign-in sheet | 0.77 | 0.75 |

So C2 is done from the east side: the badges and the stand are both in reach there.

## Routes and sight lines

Measured on the built scene in the real entry route (`FloorEntry.enter`, one player, at the lift). Widths come from a flood fill on a 0.1 m grid against every collision body, with Pip counted as 0.6 m wide, so each is accurate to about 0.1 m.

| Check | Result |
| --- | --- |
| Lift opening | **0.82 m** clear through the right door, from the jamb (z 0.16) to the trolley's collision box (z 0.98); 0.81 m from the jamb's trim, which reaches z 0.17. The two doors together are only 1.48 m wide, so 1.2 m is impossible while one is blocked. The player is 0.44 m wide and passes easily, and the gap meets the common 0.80 m minimum for a wheelchair door |
| Main routes | at least 1.6 m to the station and the stickers; at least 1.5 m to the badges, the stand, the sheet, RUN, Pip and the chairs. The floor is level: the rug has no collision |
| Turning space | a 1.5 m circle in front of every place the player uses |
| Waiting with a wheelchair | the lounge middle holds a 1.6 m circle at (2.6, 0.6), between the facing seats and open to the front |
| Counter height | 0.90 m everywhere (1.34 m ledge before) |
| Walking, C1 to C4 | 44 m in all: C1 8.2, C2 12.5, C3 14.1, C4 8.8 (revision 6: 51 m) |
| Use of the floor | furniture 17%, zone floor 5%, circulation 20%, **unused 57%** (revision 6: 43%). By band: back 78%, middle 33%, front 61%. Moving registration to the lift empties the back centre, and shorter routes also cross less floor |
| Count in view | from the lift, station, badges, trays, RUN and all four chairs, unobstructed |
| Task panel | when open, it covers the left 346 px. At the chairs the count is at x 219 to 330, so it is covered until the panel closes. Same in every layout with registration near the lift |
| Behind the station | a player walking close behind the screen is hidden from the chest down for a moment. Nothing they use is there |
| Back-wall decor | floor board, banner, clock and emblem stay visible |
| Overlaps | no moved piece's collision overlaps another, the walls or a planter |

## Finishes

| Piece | Finish |
| --- | --- |
| Existing props | keep their own materials: `wood_warm` #a86e3c, `wood_ink_trim`, `kraft_body`, brass, `cloth_terracotta` visitor seats. These are the guide's "warm desk and chair finishes", so no material overrides |
| New decor | the accent sage #789278 (same value as the theme's `theme_trim`) on the rug field, the lamp shade, the side-table top and the sage end of both registration desks; everything else from the existing palette (`wood_warm`, `wood_ink_trim`, `brass`, `brass_dark`, `paper_warm` #f4ecd8, `ink_outline` #5a3217) |
| Accent meanings | the delivery box's yellow tape (#f5c842) sits by the obstacle, which fits yellow's attention meaning. Red appears nowhere; teal stays on the screen's header, the badges and the trolley's cloth |
| Registration station | both desks use `wood_warm`, `kraft_body` and `wood_ink_trim`; the screen uses floor 2's `guest_monitor` set (`paper_warm` bezel, `screen_dark`, teal header), so both floors read as one ByteWorks sign-in system |

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones, each with one job and one anchor. The back centre has only a light job | 4 |
| R2 Focal point | the lit screen is the brightest, first-met object, framed by the L. It is left of the centre line because the user wants it at the lift | 4 |
| R3 Alignment | every turn is 0° or 90°. The two desks meet flush in an L; the chair pairs mirror each other. `Reception` x -1.53 and z -0.17 are off the 0.05 m grid so the desks meet without a gap | 4 |
| R4 Groupings | registration (two desks, screen, stand, sheet, tokens), the lounge and the delivery each read as one group | 5 |
| R5 Clearance | routes 1.5 m or more; the lift door 0.82 m, by request | 4 |
| R6 Balance | registration left, lounge right, cubicle back right, RUN front centre. The back left and back centre are light: the most likely point to lose | 4 |
| R7 Restraint | one side table instead of three tables, one leaflet stack instead of two, no added decor | 5 |
| R8 Palette | warm wood throughout, sage on both sides of the room | 4 |
| R9 Storytelling | the trolley is stuck across one lift door, registration greets you, the screen is blank until you use it | 5 |
| R10 Readability | heading, count, stand, sheet and tokens face the camera, and the count is readable from every work spot with the task panel closed | 5 |

## Missing

### Models (environment-artist)

Build each at the furniture kit's **native** scale (the desk is 0.9 m tall), so it matches the other objects and floor 1's 1.5 group scale. Origin at the centre of the base on the floor (y 0), front on +Z, long side along X. Low-poly storybook shapes with chunky bevels and the dark ink outline, matte. No lights in the models.

| Model | Purpose | Native size (placed at 1.5) | Materials | Silhouette | Anchors and collision |
| --- | --- | --- | --- | --- | --- |
| `rug.glb` | anchors a seating or reception zone (kit piece, reusable on floors 2 and 29) | 2.7 × 1.8 m, 0.02 m thick (4.05 × 2.7 × 0.03 m) | field `cloth_sage` #789278; a 0.12 m border band in `paper_warm` #f4ecd8; thin `ink_outline` edge | flat rectangle with slightly rounded corners and a slight bevel, no fringe or pattern noise | none; the object scene has no collision |
| `low_table.glb` | leaflet table in the middle of a seating group | 0.9 × 0.3 × 0.5 m (1.35 × 0.45 × 0.75 m) | top `wood_warm` #a86e3c with `wood_ink_trim` #5a3a22 edge; lower shelf `kraft_body` #b98a52 | a thin top slab overhanging four chunky square legs, with an open lower shelf at about 0.08 m. **Must read as a table, not a bench**: no cushion and no solid sides, legs clearly visible | `low_table_top_anchor` at (0, 0.30, 0); one box collision |
| `side_table.glb` | small table beside a board, a desk or the end of a seat row | 0.4 m round × 0.4 m tall (0.6 × 0.6 m) | top `paint_sage_accent` #789278 (a new material: `paint_sage` already exists in `filing_cabinet` and `open_rack` as about #8a9878) with a `wood_ink_trim` rim; turned `wood_warm` pedestal; `wood_ink_trim` round foot | round top on a single pedestal and a round foot. **Must not read as a stool**: the top is wider than the foot and visibly thin | `side_table_top_anchor` at (0, 0.40, 0); one box collision |
| `floor_lamp.glb` | marks a zone's corner or frames a focal point | 1.4 m tall, foot 0.3 m round, shade 0.36 m round (2.1 m tall, 0.54 m shade) | foot `brass_dark` #8a6a2c; pole `brass` #c9a24a, about 0.04 m thick; drum shade `cloth_sage` #789278 outside with a `paper_warm` inside rim | weighted round foot, straight pole, drum shade from y 1.0 to 1.4, tapering from 0.36 m at the bottom to 0.26 m at the top. Light comes from the floor's lighting scene | one box collision around the foot and pole (about 0.3 × 1.4 × 0.3 m) |
| `guest_token.glb` (revision 9, **interactables-artist**; built, not used on floor 1 since revision 10) | the C1 sign-in card: what a guest leaves behind after signing in | within 0.10 × 0.175 × 0.12, leaning back 30° | set by the interactables team; see "Token designs" | a small standing card with a blank signature line and a pen, face toward +Z. It must not look like a badge: no clip, no photo | pivot at bottom centre (0, 0, 0); `guest_token_label_anchor` on the card face; no collision |
| `badge_token.glb` (**redesigned and built in revision 9, same footprint and orientation; the details here describe the older model**; revision 5, **interactables-artist**: the player places it) | the C2 badge, a placeable token that reads as an ID or visitor badge at a glance | card 0.13 wide × 0.17 long × 0.012 thick; with the clip, 0.13 × 0.20 overall, 0.02 at the clip (at 1.5: 0.195 × 0.30 m) | card `paper_warm` #f4ecd8 with an `ink_outline` #5a3217 edge; header band `cloth_teal_deep` #2f716b (roughness 0.9), raised to y 0.0114-0.0127, level with the photo; photo square `kraft_body` #b98a52 with a `wood_ink_trim` #5a3a22 head-and-shoulders silhouette; two name lines `wood_ink_trim`; clip `brass` #c9a24a; slot `ink_outline` | **authored lying flat, face up (+Y), clip end toward -Z**, so it reads upright from the camera with no turn. A portrait card with softly rounded corners (about 0.012 radius) and a slight bevel. Teal band across the top 0.035; a dark slot (0.03 × 0.008) in the band; a brass clip (0.036 wide, 0.03 long, 0.018 tall) over the slot and past the card's top edge. Photo square 0.058 centred just below the band, with a simple round head and rounded shoulders. Two name lines (0.08 and 0.056 long, 0.01 thick) below the photo. Chunky but thin: no lanyard, so it stays a flat token and fits two to a tray. It must look nothing like the round `visitor_token` sticker or the standing `guest_token` | pivot at bottom centre (0, 0, 0) of the card's footprint, the card's centre at about (0, 0, 0.015); `badge_token_label_anchor` at (0, 0.013, 0.065) on the name lines, for optional text later; no collision |
| `visitor_token.glb` (**redesigned and built in revision 9, same footprint and orientation; the details here describe the older model**; revision 6, **interactables-artist**: the player places it; built and reviewed) | the C4 visitor, a placeable token that reads as a "hi, I'm a visitor" greeting sticker | bounds x -0.0788 to 0.070, y 0 to 0.0064, z -0.070 to 0.0788 (at 1.5: about 0.22 × 0.01 × 0.22 m) | body `paper_warm` #f4ecd8 with an `ink_outline` #5a3217 hull all round; band `brass` #c9a24a with a `brass_dark` #8a6a2c edge | **authored lying flat, face up (+Y), band toward -Z**, so it reads upright from the camera with no turn. A round speech bubble (radius about 0.0645 inside the hull) with a chunky tail at the lower left, toward -X and +Z, its tip 0.102 from the centre. One brass band over the top 20 % (z -0.0625 to -0.0396) with a `brass_dark` edge to z -0.0364. No bottom strip, no name line, no peel lip: the cream field (z -0.036 to 0.066) is left clear for the scene's "HI". No text modelled. It must not look like a badge (no corners, no clip) | pivot at bottom centre (0, 0, 0); `visitor_token_label_anchor` at (0, 0.008, 0.010), the centre of the cream field; no collision |

### Registration station models (interactables-artist)

**Built and placed 2026-12-26.** The four GLBs were measured against this brief and the layout, and they fit without changes.

One set, one `.blend` (`art_source/world/objects/registration_station.blend`), four GLBs, at native scale (the floor places them at 1.5). Same style rules as above. Reuse `guest_monitor`'s bezel, foot and material settings so the two read as one family, but this is a wide built-in console, not a desktop screen: twice as wide, touch-operated with no keyboard, count in a brass-framed module, no guest icon. **No text is modelled**; all words are `Label3D`s.

Screen plane: tilted back 30° (top toward -Z). `(u, v)` below are metres right and up on that plane from its centre, which is at (0, 0.34, -0.01) in the monitor's own space.

| Model | Purpose | Native size | Materials | Silhouette and details | Origin, anchors, collision |
| --- | --- | --- | --- | --- | --- |
| `registration_desk.glb` | standing-height desk that makes the station one piece | 1.60 × 0.60 × 0.56 to the desk top; body 1.50 wide × 0.46 deep, set back under the top; plinth 1.54 × 0.06 × 0.50 | top and front frame `wood_warm`; inset front panels `kraft_body`; plinth and trim `wood_ink_trim`; tray end `cloth_sage` #789278; `ink_outline` | a closed, solid front with two inset panels like `office_desk`, no drawers and no raised ledge. Sage inlay on the left end of the top, x -0.79 to -0.39, at most 0.002 proud. No keyboard. The left panel is left to the monitor's front panel; the hand-out counter shows it plain | origin at the base centre on the floor, front +Z. Anchors `registration_desk_monitor_anchor` (0.2, 0.60, 0), `registration_desk_tray_anchor` (-0.6, 0.602, 0.08). One box, 1.60 × 0.60 × 0.56 at (0, 0.30, 0). It is used twice, the second time turned -90° to form an L, so finish all four sides |
| `registration_monitor.glb` | the register board: a professional sign-in screen | bezel 1.16 × 0.64 × 0.05 on the tilted plane; about 1.16 × 0.62 × 0.37 overall | bezel `paper_warm`; screen `screen_dark` #2a2b26; header band `cloth_teal_deep` #2f716b (one step darker than floor 2, for contrast behind the heading); foot `kraft_body`; neck `wood_ink_trim`; `ink_outline` | one wide flat panel with soft corners, on a short neck and a 0.46 × 0.03 × 0.26 foot. Screen 1.08 × 0.56. Header band 1.08 × 0.19, centred at v 0.185. Leave the lower right clear for the count module. A front panel hangs below it, flush on the desk front: 0.60 × 0.44 × 0.05 at (-0.28, -0.31, 0.255), `wood_warm`. Finish the back of the screen as a plain `paper_warm` shell | origin at the foot's base centre, front +Z. Anchors `registration_monitor_title_anchor` (u 0, v 0.183), `_caption_anchor` (u -0.27, v -0.10), `_counter_anchor` (u 0.30, v -0.10), i.e. (0.30, 0.256, 0.044). One thin box, 1.45 × 0.50 × 0.02 at (-0.275, -0.33, 0.285), just in front of the desk, so the player can select the screen |
| `registration_counter.glb` | the live count built into the screen, a separate mesh so the game can select and highlight it | 0.42 × 0.31 on the tilted plane, 0.02 to 0.03 deep | frame `brass` #c9a24a, 0.02 wide; face `screen_dark`; `ink_outline` | a slim framed number window, visibly part of the monitor. Its face sits 0.01 to 0.02 in front of the screen | origin at the centre of its back face, on the screen plane; geometry already tilted 30°. Anchor `registration_counter_number_anchor` at the face centre. No collision |
| `registration_card_holder.glb` | **not used since revision 10.** The C1 holder for sign-in cards, reading as part of the station; replaces the paper tray at the sage end | 0.36 × 0.09 × 0.24 | `wood_warm` body, `wood_ink_trim` floor, `brass` front lip, `ink_outline` | a low open holder: back rail 0.09 high, sides 0.07, front lip 0.035, and one open trough for three cards. No dividers: at the code's spacing the cards almost touch. Obviously empty at a glance. No letter | origin at the base centre, front +Z. Cards rest at (-0.1, 0.02, 0.02), (0, 0.02, 0.02), (0.1, 0.02, 0.02), the positions in `TRAY_DROP_SPOTS`. No collision |

Text, all bold Fredoka (weight 700) like `guest_monitor`, `outline_size` 0, `font_size` 128, centred, turned -30° about X, 3 to 5 mm in front of its surface:

| Label3D | Scene | Text | `pixel_size` | Colour | Size on the screen |
| --- | --- | --- | --- | --- | --- |
| `Title` | `registration_monitor.tscn` | "REGISTRATION" | 0.00108 | cream #f4ecd8 | 0.92 wide in the 1.08 band (1.38 m in the room, about twice the glyph height of floor 2's "GUESTS" in the room) |
| `Caption` | `registration_monitor.tscn` | "COUNT" | 0.00095 | cream #f4ecd8 | 0.41 wide |
| `Text` | `registration_counter.tscn` | default "0"; the floor scene sets "--" | 0.0025 | amber #f5c842 | "--" is 0.26 wide in the 0.38 face |

### Object scenes (set-dresser)

| Scene | From | Collision |
| --- | --- | --- |
| `rug.tscn`, `low_table.tscn`, `side_table.tscn`, `floor_lamp.tscn` | the new models above | rug none; the others one `BoxShape3D` each |
| `paper_stack.tscn`, `paper_tray.tscn` | existing GLBs | none: they sit on furniture, like `numeric_counter` (a box here would overlap the desk's and fail the props test) |
| `cardboard_box.tscn` | existing GLB | one `BoxShape3D` |
| `guest_token.tscn`, `badge_token.tscn`, `visitor_token.tscn` (revisions 5-6; revision 9 removed the "HI" label `Hello`, so `visitor_token.tscn` now has only `Model`) | `guest_token.glb`, `badge_token.glb`, `visitor_token.glb` | none: they sit on furniture or in a tray, like `numeric_counter`. Three separate scenes, one per kind. `guest_token.tscn` and `badge_token.tscn` have children `Model` and an empty `Text` (`Label3D`, Fredoka, ink, `outline_size` 0) at the model's label anchor: on the badge laid flat (-90° about X) like the tray letters, on the guest figure tilted with the coat (-30° about X). Later logic can write a name or number; floor 1 leaves both empty. `visitor_token.tscn` (revision 6) has `Model` and one label only, a fixed `Label3D` named `Hello`: text "HI", Fredoka, `modulate` #5a3217, `outline_size` 0, `font_size` 64, `pixel_size` 0.00165, horizontal and vertical alignment centre, position (0, 0.008, 0.0025), rotation -90° about X (face up, top of the word toward -Z), `double_sided` off. Its empty `Text` is deleted, so nothing sits on top of "HI". Glyph extents: at size 64 the ink runs 51 px wide (H 4 to 41, I 48 to 55 of a 58 px advance) and 47 px tall, so 0.084 × 0.078 m native, spanning x -0.041 to 0.043 and z -0.033 to 0.045. Clearances: 0.0034 below the band's dark edge (z -0.0364), and at the lowest row (z 0.045) the bubble is 0.047 wide each side of the centre, 0.0037 past the right corner of the "I" (the tail adds room on the left). It sits 0.002 above the cream top (y 0.006), so it does not z-fight. It is 0.0075 toward -Z from the label anchor: centred on the anchor, the corners would cross the round edge unless the word shrank to about 0.075 m. A 0.09 m word does not fit with 0.003 clearance: the field is round, so the bottom corners would cross the hull |

Name every decor node uniquely (as in Layout), because the props test keys collision boxes by node name.

The next four paragraphs record revisions 3 to 6, already built. Revision 9 replaces their positions and tray letters.

Revisions 3 and 4 need no new models or object scenes: `paper_tray.tscn` and `low_table.tscn` already exist (the revision-3 tokens used `number_token.tscn`, replaced in revision 5). The trays and tokens have no collision; the supply `TokenTable` uses the low table's box. Name the new nodes as in Layout (`GuestTray`, `BadgeTray`, `VisitorTray`, `TokenTable`, `GuestToken1`-`3`, `BadgeToken1`-`3`, `VisitorToken1`-`3`); `TokenTable` must not reuse the name `LowTable`, because the props test keys collision boxes by node name.

Revision 4 adds, in the floor scene only:

- a `Label3D` child named `Label` under each of `Register/GuestTray`, `Reception/BadgeTray` and `Reception/VisitorTray` (settings in "Tray labels" under Layout);
- the removal of `Reception/FormStack`.

Revision 5 needs three new models and scenes: `guest_token`, `badge_token` and `visitor_token` (briefs above). In the floor scene it replaces all nine `number_token` instances under `TokenSupply`: `GuestToken1`-`3` with `guest_token` at local x -0.35, z -0.18 / 0 / 0.18; `BadgeToken1`-`3` with `badge_token` at local x -0.15 / 0 / 0.15, z 0; `VisitorToken1`-`3` with `visitor_token` at local x 0.35, z -0.16 / 0 / 0.16. All at local y 0.3, turned 0°, with no letter in `Text`. Node names stay the same, so nothing else changes. Floor 1 then uses no `number_token`; the scene stays in the kit for the number puzzles on other floors (PRP-01).

Revision 6 changes only the visitor stickers: the built `visitor_token.glb` is now a speech bubble, `visitor_token.tscn` swaps "HELLO" for "HI" and drops its empty `Text` (scene row above), and in the floor scene `VisitorToken1`-`3` move to local x 0.355 (from 0.35). The bubble's tail reaches 0.0788 toward -X, so at x 0.35 the column came within 0.056 m of the badge row (badge edge x 0.215); at 0.355 the gap is 0.061 m, back above the 0.06 minimum. World x stays about 0.53 (0.5325). Nothing else moves.

### Revision 9 build

**One small code change, for names only.** `room_concept_actions.gd` finds pieces by node name, so the counting works unchanged.

| File | Change |
| --- | --- |
| `art_source/world/objects/registration_station.blend`; `features/world/assets/objects/registration_desk.glb`, `registration_monitor.glb`, `registration_counter.glb`, `registration_card_holder.glb` (and their `.import` files) | models built; import them |
| `guest_token`, `badge_token`, `visitor_token` (`.blend`, `.glb`, `.tscn`) | redesigned, same names and footprints |
| `features/world/scenes/objects/registration_desk.tscn`, `registration_monitor.tscn`, `registration_counter.tscn`, `registration_card_holder.tscn` | new scenes; collision on the desk, and a thin front panel on the monitor |
| `features/gameplay/scenes/levels/floor_01_guest_area.tscn` | every group moves to the positions in Layout, and the pieces under "Removed" go. `Register`: replace `DisplayBoard` and `GuestTray`, add `RegistrationDesk` and `NumericCounter` (`Text` "--"). `Reception`: `OfficeDesk` becomes a turned `registration_desk`; add `Body` to both trays. `Seating`: add `SideTable`. Move `Pip` and override `RoomShellLounge/RunConsole`'s position. In `interactive_objects`, change `Props/Reception/NumericCounter` to `Props/Register/NumericCounter` |
| `features/world/scripts/interaction/room_object_finder.gd` | reads an optional `object_label` metadata value from the node and falls back to the node name. The floor 1 scene sets it: `GuestTray` "Registration", `BadgeTray` "Badge Stand", `VisitorTray` "Sign-in Sheet" (revision 10). The object ids do not change |
| `features/puzzles/resources/puzzles/floors/floor_01.tres` | the task panel still says "register board" and "Place zero guest tokens there"; use the challenge guide's new C1 steps |
| `features/world/tests/unit/test_room_concept_actions.gd` | the `NumericCounter/Text` path, from `Props/Reception` to `Props/Register`; add a check of the whole order: "--", 0, 2, 4, 1 |
| `docs/design/floor-asset-guide.md`, `features/world/scenes/objects/objects.txt`, `docs/design/rooms/rooms.txt` | floor 1's asset row and `Props` rows (positions), the new object scenes, status |

The selection check was repeated with the new prompt names and the real models: every row above holds. The middle badge and sticker become selectable once an outer one is taken; from the pocket the second badge is picked near the badge tray (about 0.13 m² of floor), from the east side over about 1.2 m².

### Revision 10 build

| File | Change |
| --- | --- |
| `features/world/scenes/objects/badge_stand.tscn`, `visitor_sheet.tscn` | new: `Model` and `DropSpot1`-`3`, no collision |
| `features/world/scenes/objects/registration_card_holder.tscn` | deleted |
| `features/world/scenes/objects/registration_monitor.tscn` | front panel widened from 0.60 to 1.45 |
| `features/gameplay/scenes/levels/floor_01_guest_area.tscn` | card holder and `GuestToken1`-`3` removed; the monitor node renamed from `DisplayBoard` to `GuestTray`; stand and sheet in place of the paper trays; badges and stickers in straight rows |

The revision 9 table above is a record; where it differs, this one applies.

## Decisions and open questions

| Item | Decision or question |
| --- | --- |
| Card holder and cards removed (revision 10) | The user: the registration monitor already has the counter for changing values, so a second piece that checks for registration is not needed. The rows below about cards, the holder and tray letters record revision 9 and earlier |
| Stand and sheet, straight rows (revision 10) | The user found two identical trays with stickers between them confusing, and staggered pieces untidy. Each kind now has its own holder and one straight row. **Trade-off:** the middle badge can be picked only after an end one is taken |
| Layout (revision 9, approved) | The user asked for a mix of "Welcome loop" and "Lounge at the heart". From the first: registration at the lift, a joined counter, 1.5 m routes, facing seats with a wheelchair space. From the second: the lounge in the middle of the room and a wide arrival area. **Trade-off:** 60% of the floor is unused, against 43% in revision 6, mostly at the back centre. **Recommendation:** accept it as the briefing space under the lesson board. Moving the lounge back would fill it but lengthen C3 and hide the board |
| Rejected layouts | "Open plaza" (a band of desks at the back, longest walks), "Welcome loop" and "Lounge at the heart" as drawn (the user chose a mix), and revision 7's (station in the back-left corner, one row of chairs) |
| Reception merged into registration (revision 9) | Badges and visitor stickers both belong where people sign in, so nothing was left for a second desk. The group keeps its node name, `Reception`, so no code or test path changes beyond the count's |
| Lift door width (resolved) | Decided by the user (2026-12-26): the trolley moved 0.05 m toward the camera, which leaves 0.82 m. The first 8 cm of the left door shows beside it; the trolley covers the rest. The delivery box keeps its place, 0.045 m from the trolley |
| Dated pieces (optional, not approved) | The high `office_desk` is gone from the public side. The cubicle partitions could become a lower or glazed screen, one new model. The four separate chairs stay: a bench would break C3's count |
| One count display (revision 7) | The reception `NumericCounter` is removed and its job moves into the registration screen. Two live displays would show the same number and look redundant. A second node also could not share the name cleanly: its id would become `numeric_counter_2`, which counts up when used, so the two would drift apart. The hand-out counter keeps the "B" and "V" trays |
| What the count shows (revision 7) | The current challenge's value: guests, badges, chairs, then visitors, as the old display did. The caption is the neutral "COUNT", because "GUESTS" would be wrong from C2 on. Naming the variable on the screen would need a code change, so it is not proposed |
| **Blank start (open question)** | The count starts as "--", as the story says the register is blank, and becomes "0" when the player uses the screen with empty hands. If the player presses RUN without doing that, it stays "--". `reset_room_objects()`, which only a test calls today, writes "0". **Recommendation:** keep "--"; it shows the lesson that a blank is not zero. The fallback is to start at "0" |
| New model, not `guest_monitor` (revision 7) | Floor 2's monitor is 0.56 m wide, and a readable "REGISTRATION" does not fit its header. The station shares its materials on purpose (one company system) but differs in job: floor 1 is where guests register, floor 2 is the desk's own guest tally |
| Count from the chairs (corrected in revision 8) | Revision 7 said the count was out of view from the chairs. That came from testing in `main_gameplay.tscn`. In the real entry route the camera is held inside the room and the count is in view from every chair, today as well. Only the open task panel covers it |
| Player start (corrected in revision 8) | Revision 7 reported two players. That happens only in `main_gameplay.tscn`. Through `FloorEntry` there is one player, at the lift (-6.2, 0, 0.5) |
| Prompt names (revision 10) | "Registration" (`GuestTray`), "Badge Stand" (`BadgeTray`) and "Sign-in Sheet" (`VisitorTray`) replace the names made from the node names. The nodes keep their names because the code and tests use them |
| Guest tokens become sign-in cards (revision 9) | Players could not tell what a "guest token" was. The user asked to keep the piece in another form, not to remove it. A card left by each guest gives zero a reason: the holder is empty because nobody has signed in |
| Trolley in revision 6 | Revision 6 left 0.93 m of the lift open but did not block one door clearly. Revision 9 covers the left door, all but its first 8 cm |
| Staff office chair (C3 risk) | Removed with the staff side of reception: Pip hosts standing up. It also ends the risk of players counting five chairs. FUR-02's office chair still appears at the Director's desk |
| Prop scale | The saved scene scales its groups (Register 1.4, the rest 1.5); native props looked doll-sized in the 14.3 × 9.7 m room. This spec uses **1.5 on every group**, so one kit scale applies to the furniture and the new decor. **Recommendation:** keep 1.5. If more floors need it, consider baking it into the object scenes later rather than repeating group scales |
| Token starting state (revision 3) | All 6 pieces start on the hand-out counter; the badge stand and sign-in sheet start empty, so no challenge looks solved before the player acts |
| Drop spots | One per variable, so the room shows the lesson: each name (`guests`, `badges`, `visitors`) has its own place that holds a value. Guests are counted on the registration screen; the badge stand is "by the counter", as C2 says; the sign-in sheet is the last stop before the lounge |
| C4 visitor spot (resolved, revision 9) | The sign-in sheet stands at registration: the first visitor signs in and gets the sticker there. It is at the other end of the counter from the badge stand, so two variables never share a spot |
| Token count | 3 badges and 3 stickers. C1 needs no pieces, because the screen shows zero guests; C2 needs 2 of 3 badges and C4 1 of 3 visitors, so each step is a choice rather than "take everything". The room shows both kinds from the start |
| Tray labels (revision 4) | The room-critic found the badge and visitor trays could not be told apart (R10 = 3). Each tray now carries its letter, laid flat on the tray floor (see "Tray labels" under Layout). The brief asked for the +Z front edge, but that edge is only 0.083 m tall native, so a letter there would be about 3 px and seen nearly edge-on. Laid flat, the letter is the same 0.1 m glyph as on the tokens. The labels are floor-scene children of the tray instances, not part of the shared `paper_tray.tscn` |
| PRP-02 for floor 1 (guide gap) | The two drop trays use the `paper_tray` model, which is PRP-02 in `floor-asset-guide.md`. Neither floor 1's row (line 46: ENV-01, ENV-02, FUR-01, FUR-02, PRP-01, UI-01, UI-02) nor PRP-02's own row (line 32: floors 5, 7-8, 14-15, 17, 19, 21, 24, 26, 28, 30) lists floor 1. **Recommendation:** the guide owner adds floor 1 to PRP-02, used as drop trays for the C2 and C4 tokens. The spec does not edit the guide |
| Tray liner contrast | Skipped: the letters already separate the trays, and a contrasting liner would be a change to the `paper_tray` model |
| Badge design (revision 5) | The user asked for badges that read as badges. `BadgeToken1`-`3` become a new `badge_token` model: a flat ID card with a clip, teal band, photo and name lines, built by the interactables-artist because the player places it. It is a new model, not a variant of `number_token`, because the token is a round standing disc and a badge needs a different silhouette, not just a different label. The guest and visitor tokens were redesigned afterwards (see "Three token kinds") |
| Badge letter (resolved, revision 10) | No letters: the badge stand and the sign-in sheet replaced the lettered trays |
| Badge header colour (resolved) | Darkened to `cloth_teal_deep` #2f716b (roughness 0.9), raised to y 0.0114-0.0127, level with the photo: `cloth_teal` #5f8c86 washed out under the golden light. It is still the "information" teal family, so the badge reads as issued by reception. The asset review passed it |
| Three token kinds (revision 5) | Superseded for the guest piece by revision 9. The user asked for guest and visitor tokens that read as what they are, like the badge. Guests become a standing paper-doll figure (a person), visitors a flat round "hello" sticker, badges stay the ID card. Three separate scenes, not one scene with variants: each kind has its own model and anchor, there is no switching logic to write, and each is named for what it is. The first guest mock-up (a small terracotta peg) blended with the wood; the dark green coat and big cream head fixed that. `number_token` is no longer used on floor 1 |
| Visitor sticker readability (resolved, revision 6) | The room-critic found the round sticker read only as "a round label", and "HELLO" was about 2 px tall at the fixed overview camera. The user chose a speech-bubble sticker printed "HI": the bubble with its tail is the silhouette, and "HI" is two large glyphs filling the cream field (0.13 m wide in the room). Checked in zoomed and full-camera mock renders with the built model |
| Design note: token readability | At the fixed preview camera (about 21 m away), a token is 15-25 px, so each token must read by its silhouette plus at most one or two large glyphs. Small printed words, name lines and fine detail do not survive; use them only as texture, never as the cue |
| Signed or blank cards (resolved) | Decided by the user (2026-12-26): the supply cards are unsigned, with a signature line and a pen but no scribble. Three signed cards would contradict "nobody has signed in" |
| **Sticker mark (needs the user)** | The built sticker shows a tick on a round peel-off sticker. The user chose the "HI" speech bubble in revision 6 and has since asked for a redesign, so they should confirm the tick |
| **Token colours (check at review)** | The cards must stay clear of the badges, since both are cards. **Recommendation:** judge the new models side by side at the overview camera, in grey as well as in colour, before the build |
| **Sticker yellow (check at review)** | The built sticker uses `paper_highlight` #f5c842, the game's "attention" yellow. Earlier revisions chose `brass` #c9a24a to avoid that. **Recommendation:** return to `brass`, unless the critic finds the yellow clearer |
| Tray letters | Removed in revision 10 |
| Mock-up (revision 9) | Placeholder shapes in a scratch copy of the floor, entered through `FloorEntry.enter` at 1280 × 720. A scratch copy of `test_room_concept_actions.gd`, with only the scene and label paths changed, passes on it, and the C1-C4 order reads "--", 0, 2, 4, 1. The old token models stood in for the new ones. Nothing in the repository was changed |
| Box beside the obstacle | One `cardboard_box` is used as decor beside the trolley, as the style guide's decor kit allows. It keeps the delivery one group and stays out of the way in (z 0.16 to 0.98) |
| R2 and accent colour | Under golden light, sage #789278 can drift toward khaki. I recommend the environment-artist check the rug and lamp shade in the floor render and, if needed, deepen the rug field one step (for example toward #6b856b) while keeping the lamp shade and the desks' sage ends on #789278 |
| Mock-up | Revision 1 was checked with a scratch mock-up (placeholder shapes for the then-missing models). Revision 3 was checked on the built scene with the changes applied in a scratch script: preview camera, top-down, and zoomed on the counter and on the register. Nothing in the repository was changed |
