# Floor 4: Supply Counter, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_04_supply_counter.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`, which also places the `RunConsole` at (0, 0, 2.10)), `lighting_dawn.tscn` (`LightingDawn`: rainy dawn, lilac light from the right-rear windows, warm lamps), `PreviewCamera` (keep as is). No `Flicker` |
| Theme | `features/world/resources/office/themes/floor_04_supply_counter.tres` (walls pale sage plaster #dee0cb, terracotta quarry tiles #8a6856 / #785747, grout #4d382e, trim sage #78965c) |
| Concept | "Running Low", no captions. Every container starts empty and the player moves every item. The trolley in the back-left delivery bay is unloaded onto two shelves on either side of it: the folder rack (C4) and a new three-row supply shelf with paper on top, pen boxes in the middle and staple boxes at the bottom (C1, C3). The visitor forms are restocked at the front clerk's cubicle desk, where she sits working at her laptop (C2). The delivery count is built in a received tray on the counter's centre line, beside the delivery note (C3). Objects identify themselves by their packaging and contents; the hover name is the accessible fallback. The pallet from the last drop still blocks the short aisle beside the lift |
| Status | **Revision 5: Approved and built (fix rounds 1-2 applied)** (2026-12-28, user approved with the row pictograms, a blank delivery note and the rear clerk as built). Build notes: each shelf row holds a second, offset `supply_shelf.glb` instance with every mesh but its row hidden (the row meshes cannot be referenced alone without changing the GLB import), so a row's hidden copies widen its vertical bounds but not its footprint; the counter stand spot is 5 mm south of (0.30, -1.17), where the body clears the desk; the three rows' `object_label`, `variable_key` and `hide_value_readout` live on the row nodes in `supply_shelf.tscn` (a floor re-save on 2026-12-29 dropped them as instance overrides) |
| Test | `features/world/tests/unit/objects/test_floor_04_props.gd`, `features/gameplay/tests/integration/test_run_check_floors.gd` (floor 4 part), `features/world/tests/unit/test_object_highlight_readout.gd`. The first two are rewritten for revision 5 (paths, DropSpot counts, no captions; `test_floor_04_props.gd` includes the 72-state facing scan) and pass |

## Revision history

| Revision | What changed | State |
| --- | --- | --- |
| 1-3 | Lettered bins and a TOTAL display (1); the player stacks every item, with labelled trays and four folder shelves (3) | Superseded |
| 4 | Delivery bay (folder rack, trolley, PAPER shelf, two leftover stands), PENS and STAPLES floor mats, FORMS tray on the intake table, DELIVERED mat on the counter, Label3D captions on every container; Round 2 cubicles with seated clerks; fix round 1 | Built (2026-12-28); room-critic scored 4 on every rule |
| **5 (this spec)** | User decisions. **Removed:** every Label3D caption (PAPER, FOLDERS, PENS, STAPLES, FORMS, DELIVERED); the PAPER `open_rack`; the PENS and STAPLES mats; the DELIVERED `welcome_mat`; `BoxToken2`; the forms on the intake table. **Added:** `supply_shelf` (three rows: `ReamTray`, `PenBoxTray`, `StapleBoxTray`) where the PAPER shelf stood; new `paper_ream`, `pen_box` and `staple_box` items; the forms desk on `CubicleFront` (`FormTray`, 4 leftover forms, a pad of 3, a laptop; `FrontClerk` uses the computer); a `paper_tray` received tray, a `job_card` delivery note and one empty-box supply on the counter; a log laptop on the intake table. **Kept:** the folder rack (now uncaptioned) with its stand, found folder and the box on the trolley; the ream stand; the trolley; the pallet; the counter, rug, piers, back rack and cartons, cabinet, lamps, planters; Round 2 | Approved and built (fix rounds 1-2 applied), 2026-12-28 |

## Story

The supply counter after the morning rush: a delivery trolley is unloaded onto bare shelves (paper, pens and staples on one three-row shelf, folders on their own rack), the forms clerk's tray is refilled at her desk, and the counter's received tray piles up the boxes that came in.

**Accent colour:** sage #78965c (`theme_trim`; the kit's `cloth_sage` and `paint_sage` match it), three times: the customer rug, the back-right open rack and the filing cabinet. The folder rack, the two stands and the bay lamp stay overridden to wood or cream, and the new shelf has no sage, so the count stays at three. The new packaging colours (cobalt pens, mustard staples) are product colours, not accents (see R8).

## Sources

| Source | What it requires |
| --- | --- |
| `floor-challenge-guide.md`, Floor 4 (unchanged) | Objective "Add deliveries to existing stock." Concept "Addition." Props: "Paper shelf, form tray, delivery cart, pen and staple boxes, DELIVERED spot, folder rack." Obstacle: "Boxes block the short aisle. Take the alternate aisle." "Nothing on this floor adds for you: you stack every item yourself, and the pile is the number." Pip's rule: "New stock goes on top of old stock" |
| Guide C1 (Guided) | "Stack three reams on it, then carry the two delivered reams from the cart and stack them on top without clearing the shelf." `paper_reams = 3; paper_reams = paper_reams + 2` |
| Guide C2 (Act) | "Put four forms in the form tray, then stack three more from the pad on top." `visitor_forms = 4; visitor_forms = visitor_forms + 3` |
| Guide C3 (Act) | "Unload two boxes of pens onto the PENS spot and three boxes of staples onto the STAPLES spot. Count both, then stack five empty boxes on the DELIVERED spot. Leave the pens and staples where they are." `boxes_delivered = pen_boxes + staple_boxes` |
| Guide C4 (Explain) | "Put two folders on the folder shelf. Stack the three folders from the delivery box on top, then the one found behind the cart." `manila_folders = 2; + 3; + 1` |
| `features/puzzles/resources/puzzles/floors/floor_04.tres` (unchanged) | C1 `{paper_reams: 5}`; C2 `{visitor_forms: 7}`; C3 `{pen_boxes: 2, staple_boxes: 3, boxes_delivered: 5}`; C4 `{manila_folders: 6}` |
| `floor-asset-guide.md`, floor 4 row | ENV-01, FUR-01 (counter), FUR-03 (work table), STO-01 (cabinet), STO-02 (open racks), PRP-01 (tokens), OBS-01 (boxes on a pallet), OBS-02 (the cart, as decor). Floors place object scenes, never GLBs. The row still describes revision 4 (see Decisions) |
| User decisions for revision 5 | 1: no floating captions; hover `object_label` is the fallback. 2: a three-row supply shelf, one tray container per row (reams 5, pens 2, staples 3 DropSpots); the mats go. 3: new pen box (long, slim, cobalt, white band with a pen drawing, clear window showing pen tips), staple box (small near-cube, mustard, dark band with a staple drawing), wrapped bond ream; no signal red, green or teal. 4: the forms move to a Round 2 cubicle with a seated clerk at the computer. 5: the folders keep their own rack, stand, box and found folder. 6: DELIVERED becomes a received tray beside a delivery note, with the endless empties beside it. 7: the trolley still brings 2 reams, 2 pen boxes, 3 staple boxes and the folder box; the leftover reams keep a source. Unchanged: empty starts, finite exact supplies (endless empties only), hidden counts, pallet, OperationsManager at the lift |
| `interior-style-guide.md` | R1-R10 and the decor kit. R7: no decor may look like a counted prop, so there are no loose reams, forms, folders or small boxes as decor, and the decor cartons stay large and closed |

## Challenge walkthrough

Every container starts empty. Every supply is finite and exact, except C3's empty boxes, which are endless. "Stand" is a measured spot from which the supply and its container are both within the 0.5 m reach (see Room measurements).

| Step | Container (hover name) | Supplies, in the order used | Where the player stands |
| --- | --- | --- | --- |
| obstacle | - | - | The pallet (x -6.66 to -5.44) and the intake table (x -5.015) leave 0.425 m, under the player's 0.44 m: the short aisle north of the lift is shut. Take the alternate aisle (x -3.785 to -2.20) north, then the cross aisle west or the back aisle |
| C1 | `SupplyShelf/ReamTray`, the shelf's open top row ("Paper Shelf") | 1. `ReamToken`-`3`: 3 reams stacked on the ream stand east of the shelf ("Leftover Ream"). 2. `ReamToken4` on `ReamToken5`: 2 reams stacked on the trolley's north-east corner ("Delivered Ream") | 1. (-1.50, -4.20): shelf 0.25, stand 0.25. 2. (-2.85, -4.10), between the trolley and the shelf (the body stops there): facing NW picks the reams in every state of unloading (fix round 2 facing scan) |
| C3, unloading | `SupplyShelf/PenBoxTray`, middle row ("Pen Shelf"); `SupplyShelf/StapleBoxTray`, bottom row ("Staple Shelf") | `PenBoxToken`, `PenBoxToken2`: 2 cobalt pen boxes stacked long side along Z at the middle of the deck's east edge; `StapleBoxToken`-`3`: 3 mustard staple boxes stacked at the east edge further south | the same spot (-2.85, -4.10): facing W picks the pens, SE/S/SW the staples, in every state (fix round 2 facing scan); every row in reach. Holding a box, E goes to the row of its kind (see Code needed) |
| C3, count | `SupplyCounter/BoxTray`, the received tray on the counter's centre line ("Received Tray") | `BoxToken`: an empty kraft box east of the tray (endless, "Empty Box") | on the rug at (0.30, -1.17): tray 0.24, box 0.34 |
| C2 | `FormsDesk/FormTray` on the front cubicle's ledge ("Forms Tray") | 1. `FormToken`-`4`: the 4 forms left, stacked west of the tray ("Leftover Form"). 2. `FormToken5`-`7`: the new pad of 3, east of it ("New Form") | 1. (4.00, 0.95): tray 0.33, leftovers 0.38. 2. (5.10, 0.95): tray 0.38, pad 0.38 |
| C4 | `DeliveryBay/FolderTray`, the folder rack ("Folder Shelf") | 1. `FolderToken2` on `FolderToken` on the folder stand ("Leftover Folder"). 2. `FolderToken3` on `FolderToken4` on `FolderToken5`, lying flat in the open box mid-way down the trolley ("Delivered Folder"). 3. `FolderToken6` on the floor between the rack and the trolley ("Found Folder") | (-5.49, -4.23) for the stand (the body stops 7 mm short of -5.50): SW/W/NW pick the stand's top folder. (-4.14, -4.23) for the box and the found folder: E/SE/S pick the box's top folder, N (and NE while the box is full) the found folder, in every state of C4 with the bay full or unloaded (fix round 3 facing scan); the rack is 0.22 and 0.30 away |

Each source has its own place, so the Explain answer is visible in the room: the stand (left), the trolley (delivered), the floor (found). An empty-hand press on a container takes back the last item placed.

## Room measurements

From `measure_room.gd -- 4` and `measure_objects.gd` (2026-12-28). Units are metres; +Z faces the camera. The shell is unchanged.

| Item | Value |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45; tile top y 0.01 |
| Usable area | x -6.60 to 6.60 (heater covers), z -4.92 (back pilaster feet) to 4.45 |
| Entrance | the elevator in the left wall, z 0.1 to 1.7, the only entrance. Call plate z 1.95 to 2.15 |
| Left wall | windows (not doors) at z -3.87 to -1.53 and 2.45 to 3.47, heater covers x -6.85 to -6.60; pilasters z -1.10 to -0.60 and -4.75 to -4.25 |
| Right wall | windows at z -3.82 to -2.68, -1.57 to 1.17, 2.28 to 3.42 with heater covers; pilasters z -4.75 to -4.25, -2.38 to -1.88, 1.48 to 1.98 |
| Back wall | solid to y 4.20 (wainscot face z -5.05); pilaster feet x ±6.50 to ±7.00 and ±2.85 to ±3.35, z -5.22 to -4.92 |
| Back-wall decor | floor board x ±2.21, y 1.44 to 4.32; banner x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64; emblem x 4.20 to 5.64; double sconces x ±2.71 to ±3.49 |
| Shell props | `RunConsole` x -0.34 to 0.34, z 1.78 to 2.42, 1.19 tall. No planters or living wall in the shell |
| Camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. A +Z face is foreshortened to 0.5, a top face to 0.87 |
| Pier sight line (new) | `PierRight` is 4.30 tall at x 2.71 to 3.29, z 1.11 to 1.69. Measured from the camera, it hides anything on the front cubicle's ledge (y 1.32, z 0.2 to 0.65) west of x 3.80. Every ledge item starts at x 3.845 or more (seen in the mock) |
| Player reach (code) | `floor_controls.gd`: a prop is usable within 0.5 m horizontally of its visual bounds (`_measure_horizontal_clearance`), or 0.85 m when the forward ray at 0.35 or 0.75 m hits its collider. Player body radius 0.22. The picker is horizontal only, so the three shelf rows (same footprint, different heights) are equally near. Holding an item, `find_held_kind_tray` picks the nearest tray of the item's kind within 0.5 m before anything else |

### Object sizes

| Model | Native w × h × d | As placed (scale) | Notes |
| --- | --- | --- | --- |
| `supply_shelf` (new) | 1.10 × 1.285 × 0.42 | 1.0 | row tops y 1.24 (open top), 0.70, 0.16; the same silhouette as the folder rack |
| `paper_ream` (new) | 0.32 × 0.07 × 0.24 | 1.0; stacked two high and unturned on the trolley (x -3.46 to -3.14, z -4.66 to -4.42) | replaces `paper_stack` as the ream |
| `pen_box` (new) | 0.30 × 0.06 × 0.10 | 1.0 | |
| `staple_box` (new) | 0.14 × 0.12 × 0.12 | 1.0 | |
| `open_rack` | 1.23 × 1.43 × 0.47 | 1.105 × 1.285 × 0.421 (0.9) | the folder rack; top shelf y 1.24 placed |
| `side_table` | 0.42 cube | 1.0, top y 0.40 | the two stands |
| `office_trolley` | 0.56 × 0.94 × 1.00 | 0.84 × 1.41 × 1.50 (1.5) | deck x -3.86 to -3.14, z -4.76 to -3.44 at y 0.31 placed |
| `paper_tray` | 0.333 × 0.083 × 0.267 | 0.55 × 0.137 × 0.44 (1.65) | contents anchor y 0.02 native (floor y 1.357 placed); fits the counter ledge (0.446 deep) |
| `parcel_token` (empty box) | 0.21 × 0.16 × 0.165 | 0.231 × 0.176 × 0.182 (1.1) | two side by side fill the tray's inside (about 0.49) |
| `job_card` | 0.26 × 0.376 × 0.04 | 0.39 × 0.56 × 0.06 (1.5) | the delivery note, leaning back 40° |
| `laptop` | 0.372 × 0.244 × 0.289 | 0.56 × 0.37 × 0.43 (1.5) | lid on +Z, screen facing -Z |
| `form_tray` | 0.61 × 0.24 × 0.29 | 0.82 × 0.33 × 0.39 (1.35) | scaled down from 1.5 to fit the ledge east of the pier sight line |
| `form_token` | 0.14 × 0.008 × 0.20 | 0.21 × 0.012 × 0.30 (1.5) | |
| `office_desk` (cubicle) | 1.46 × 0.90 × 0.74 | 2.19 × 1.35 × 1.11 (1.5) | front cubicle desk x 3.21 to 5.39, z -0.45 to 0.66; ledge top y 1.324, about z 0.20 to 0.65; work top y 0.93 |
| `cardboard_box_open`, `file_folder`, `work_table`, `cardboard_box`, `table_plant`, `floor_lamp` | as revision 4 | as revision 4 | |

## Top-down plan

One character is 0.25 m; character i is centred on x = -7.0 + 0.25 i (x 0 is character 28); each row's z is on the right. Back wall at the top. Containers are shown empty, as the room starts; `+` marks the stand spots from the walkthrough.

```text
#########################################################  z -5.12
#    v 1111  TTT  3333 v                    RRRRRRRRppp #  z -4.88
# fffv 1111k Trr  3333 v                    RRRRRRRRppp #  z -4.63
# fff        bbr                            RRRRRRRRppp #  z -4.38
#     +    + bbn +    +                                 #  z -4.13
#            bbn                                        #  z -3.88
wh           TTs                                       hw  z -3.63
wh           TTT                         |=========    hw  z -3.38
wh                                       |  qqq        hw  z -3.13
wh                                       |  qqq        hw  z -2.88
wh                                       |  qqq         #  z -2.63
wh                  DDDDDDDDDDDDDDDDD    KKKKKKKKK  BBB #  z -2.38
wh                  DgDDDDDDDDDDDDDgD    KKKKKKKKK  BBB #  z -2.13
wh      IIIII       DDDDDDDDDDDDDDDDD    KKKKKKKKK  BBB #  z -1.88
wh      IgIII       DDDDDDjMMMeDDDDDD    KKKKKKKKK      #  z -1.63
# XXXXX IIIII       DDDDDDDDDDDDDDDDD    |=========    hw  z -1.38
# XXXXX IIIII       ~~~~~~~~~+~~~~~~~    |  qqq        hw  z -1.13
# XXXXX IIIII       ~~~~~~~~~~~~~~~~~    |  qqq        hw  z -0.88
# XXXXX IIccI       ~~~~~~~~~~~~~~~~~    |  qqq        hw  z -0.63
# XXXXX IIccI       ~~~~~~~~~~~~~~~~~    KKKKKKKKK     hw  z -0.38
# XXXXX IIIII       ~~~~~~~~~~~~~~~~~    KKKKccKKK     hw  z -0.13
L       IIIII       ~~~~~~~~~~~~~~~~~    KKKKKKKKK     hw  z 0.13
L       IIIII       ~~~~~~~~~~~~~~~~~    KKKoFFFKo     hw  z 0.38
L                   ~~~~~~~~~~~~~~~~~    |             hw  z 0.63
L                   ~~~~~~~~~~~~~~~~~       +   +      hw  z 0.88
L              CCC  ~~~~~~~~~~~~~~~~~  CCC             hw  z 1.13
L              CCC  ~~~~~~~~~~~~~~~~~  CCC              #  z 1.38
L              CCC                     CCC              #  z 1.63
#                          QQQ                          #  z 1.88
#                          QQQ                          #  z 2.13
#                          QQQ                         hw  z 2.38
wh                                                     hw  z 2.63
whfff                                               fffhw  z 2.88
whfff                                               fffhw  z 3.13
wh                                                     hw  z 3.38
# ppp                                               ppp #  z 3.63
# ppp                                               ppp #  z 3.88
# ppp                                               ppp #  z 4.13
#                                                       #  z 4.38
#########################################################
```

| Mark | Piece |
| --- | --- |
| `#` `w` `h` `L` | wall; window; heater cover; elevator opening (the only entrance) |
| `f` (back left) | zone 2: the bay lamp |
| `v` | zone 2: the leftover stands (west: 2 folders; east: 3 reams) |
| `1` `k` | zone 2: the folder rack (C4); the found folder on the floor in the gap |
| `T` `b` `r` `n` `s` | zone 2: the trolley (handle at the wall); open box (turned 90°, west half) with 3 folders lying flat in one stack; 2 delivered reams stacked; 2 pen boxes; 3 staple boxes |
| `3` | zone 2: the three-row supply shelf (C1 top row, C3 middle and bottom rows) |
| `I` `c` `g` | zone 1: intake table; log laptop; table plant |
| `X` | the obstacle: pallet with three cartons (OBS-01) |
| `D` `j` `M` `e` `g` `~` `C` `Q` | zone 3: counter; delivery note; received tray (C3) on the centre line; empty-box supply; desk plants; sage rug (accent 1); piers; RUN console |
| `K` `q` `\|` `=` (front cubicle) `o` `F` `c` | zone 4: the forms desk: desk, seated clerk at the chair, partitions; leftover forms (west) and new pad (east); forms tray (C2); her laptop |
| `K` `q` (rear cubicle) | zone 4: the second clerk's cubicle (decor) |
| `R` `p` `B` | zone 4: back rack with six closed cartons (accent 2); planters; filing cabinet with a plant (accent 3) |
| `f` `p` (front corners) | corner floor lamps and planters |

## Zones

| Zone | Job | Anchor | Contents | Extent (world) |
| --- | --- | --- | --- | --- |
| 1 Arrival and intake | where the player arrives; the last drop's pallet is still in the aisle beside the table where deliveries are logged | the intake table (work table turned 90°) | clear lift landing, intake table with the log laptop and a table plant, pallet with cartons, front-left lamp and planter | x -6.60 to -3.785, z -1.965 to 4.20 |
| 2 Delivery bay | C1, C3 (unloading) and C4: the trolley is unloaded onto the shelves on either side of it, on top of what was left | the trolley, framed by the folder rack and the supply shelf (one silhouette, 1.40 m pitch), each with its leftover stand outside it | bay lamp, folder stand, folder rack, trolley with its load, found folder, supply shelf, ream stand | x -6.60 to -1.04, z -4.92 to -3.38 |
| 3 Supply counter (focal) | C3: the delivery count is built on the counter's centre line | the counter under the floor board | counter with the delivery note, received tray and empty-box supply, two desk plants, rug, piers, RUN console | x -3.30 to 3.30, z -2.50 to 2.45 |
| 4 Forms desk and back stock | C2 at the front clerk's desk; shows the room is staffed and stocked | the front cubicle (the forms desk) under the back rack | forms desk (tray, leftovers, pad, laptop, seated clerk), rear cubicle and clerk, back rack with cartons, back-right planter, cabinet with a plant, front-right lamp and planter | x 3.10 to 6.60, z -4.95 to 4.20 |

Zones 1 and 2 are separated by the cross aisle (z -3.38 to -1.965, 1.415 m; the mats are gone); zones 1 and 3 by the alternate aisle (1.585 m); zones 2 and 3 by the back aisle (z -4.45 or -3.38 to -2.50); zones 3 and 4 by the walkway beside the counter (x 2.20 to 3.13, 0.93 m).

## Layout

Every group is a `Node3D` under `Props`. Group origins are world positions; "Local" is the child's position inside the group (world = origin + scale × local). `DeliveryBay` and the new `FormsDesk` are unscaled, so their locals are plain world offsets; `SupplyCounter` and `IntakeTable` keep scale 1.5. Turns are about Y; +Z faces the camera. "Label" is `metadata/object_label`. Every container carries `metadata/variable_key` and `hide_value_readout`. Every supply except the empty box is finite (no `endless_supply`). Stacked supplies have no colliders and are listed top item first in `interactive_objects`. No `Label3D` caption anywhere; the new models carry no `Text` label.

| Group (origin, scale) | Piece | Scene or model | Asset ID or decor | Purpose | Local | World centre and footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IntakeTable` (-4.40, 0, -0.75), 1.5 (kept) | `WorkTable` | `work_table.tscn` (kept) | FUR-03 | the island that, with the pallet, shuts the short aisle | (0, 0, 0) | x -5.015 to -3.785, z -1.965 to 0.465 | 90° | - | yes |
| | `TablePlant` (kept) | `table_plant.tscn` | decor | the table's north-west corner | (-0.20, 0.62, -0.60) | (-4.70, 0.93, -1.65) | 0° | - | no |
| | `LogLaptop` (new) | `laptop.tscn`, local scale 1.0 (1.5) | decor | the delivery log, screen toward the alternate aisle; gives the table a job now the forms have moved | (0.10, 0.62, 0.20) | (-4.25, 0.93, -0.45); x -4.465 to -4.035, z -0.73 to -0.17 | -90° (screen faces +X) | +X | no |
| `Obstacle` (-6.05, 0, -0.75), 1.5 (kept) | `Pallet`, `Box1`-`3` | as built | OBS-01 | shuts the short aisle | as built | pallet x -6.66 to -5.44, z -1.51 to 0.01 | boxes off-square on purpose | - | yes |
| `DeliveryBay` (-3.50, 0, -4.66), 1 (kept) | `BayLamp`, `FolderStand`, `FolderToken`, `FolderToken2`, `Trolley`, `FolderToken6`, `ReamStand` | as built (revision 4 values) | decor, STO-02, PRP-01 | the bay's west half, the trolley and the east stand | as built | as revision 4 | as built | as built | as built |
| | `FolderBox` (moved, fix round 3) | `cardboard_box_open.tscn`, scale 0.9, collision off (as built) | OBS-01 open, decor | the delivery box; scale 0.9 so three flat folders fit inside its walls (at 0.5 they clipped through them) | (-0.08, 0.31, 0.575) | (-3.58, 0.31, -4.085); x -3.86 to -3.30, z -4.40 to -3.77 (flaps out), floor y 0.324 | 90° | +X | no |
| | `FolderToken3`-`FolderToken5` (fix round 3) | `file_folder.tscn`, scale 0.85, lying flat (-90° about X, as the stand's folders), finite, label "Delivered Folder" | PRP-01 | C4 supply 2, one stack in the box, `FolderToken3` on top | (-0.08, 0.42 / 0.382 / 0.344, 0.6835) | (-3.58, 0.344-0.42, -3.9765) origin; footprint x -3.73 to -3.43, z -4.20 to -3.97 | 0° | up | no |
| | `FolderTray` (kept, caption deleted) | `open_rack.tscn`, scale 0.9, wood frame, label "Folder Shelf", `variable_key = "manila_folders"`, `DropSpot1`-`7` as built | STO-02 | C4 container | (-1.40, 0, 0) | (-4.90, 0, -4.66); x -5.4525 to -4.3475, z -4.87 to -4.45 | 0° | +Z | yes |
| | `SupplyShelf` (new, replaces `ReamTray` `open_rack`) | `supply_shelf.tscn` | STO-02 (new variant) | the three-row shelf for paper, pens and staples; same footprint and height as the folder rack, so the bay stays symmetric about the trolley | (1.40, 0, 0) | (-2.10, 0, -4.66); x -2.65 to -1.55, z -4.87 to -4.45; 1.285 tall (five reams reach 1.59) | 0° | +Z | yes: one `Body` on the shelf root (not under a row), so the forward ray never picks a row |
| | `SupplyShelf/ReamTray` | row node in the scene, label "Paper Shelf", `variable_key = "paper_reams"` | PRP-01 container | C1 container: the open top row | scene (0, 1.24, 0) | top y 1.24 | - | up | no |
| | `ReamTray/DropSpot1`-`5` | `Node3D`, row-local | - | one column, staggered ±0.015 so each ream's edge shows | (-0.015 odd n / +0.015 even n, 0.07 (n - 1), 0) | world (-2.115 / -2.085, 1.24-1.52, -4.66) | 0° | - | no |
| | `SupplyShelf/PenBoxTray` | row node, label "Pen Shelf", `variable_key = "pen_boxes"` | PRP-01 container | C3 container: the middle row | scene (0, 0.70, 0) | top y 0.70 | - | up | no |
| | `PenBoxTray/DropSpot1`-`2` | `Node3D`, row-local | - | two boxes side by side at the row's front, long side along X | (-0.16 / 0.16, 0, 0.08) | world x -2.26 / -1.94, z -4.58 | 0° | - | no |
| | `SupplyShelf/StapleBoxTray` | row node, label "Staple Shelf", `variable_key = "staple_boxes"` | PRP-01 container | C3 container: the bottom row | scene (0, 0.16, 0) | top y 0.16 | - | up | no |
| | `StapleBoxTray/DropSpot1`-`3` | `Node3D`, row-local | - | three boxes side by side at the row's front | (-0.17 / 0 / 0.17, 0, 0.07) | world x -2.27 / -2.10 / -1.93, z -4.59 | 0° | - | no |
| | `ReamToken`-`ReamToken3` | `paper_ream.tscn`, finite, label "Leftover Ream" | PRP-01 | C1 supply 1, stacked on the ream stand | (2.25, 0.40 + 0.07 n, 0), n = 0-2 | (-1.25, 0.40-0.54, -4.66); x -1.41 to -1.09, z -4.78 to -4.54 | 0° | - | no |
| | `ReamToken4`, `ReamToken5` | `paper_ream.tscn`, finite, label "Delivered Ream" | PRP-01 | C1 supply 2, stacked (`ReamToken4` on top) on the deck's north-east corner, west of it the folder box (0.02 gap) | (0.20, 0.38, 0.12) on (0.20, 0.31, 0.12) | (-3.30, 0.31 / 0.38, -4.54); x -3.46 to -3.14, z -4.66 to -4.42; top y 0.45 | 0° | +Z | no |
| | `PenBoxToken`, `PenBoxToken2` | `pen_box.tscn`, finite, label "Pen Box" | PRP-01 | C3 lot 1, stacked long side along Z at the middle of the deck's east edge, due west of the bay stand | (0.31, 0.31 + 0.06 n, 0.56) | (-3.19, 0.31 / 0.37, -4.10); x -3.24 to -3.14, z -4.25 to -3.95 | 90° | +X | no |
| | `StapleBoxToken`-`StapleBoxToken3` | `staple_box.tscn`, finite, label "Staple Box" | PRP-01 | C3 lot 2, stacked at the deck's east edge south-west of the bay stand | (0.29, 0.31 + 0.12 n, 0.92) | (-3.21, 0.31-0.55, -3.74); x -3.28 to -3.14, z -3.80 to -3.68; top y 0.67 | 0° | +Z | no |
| `SupplyCounter` (0, 0, -2.0), 1.5 (kept) | `DeskLeft`, `DeskRight`, `Rug`, `DeskPlantLeft`, `DeskPlantRight` | as built | FUR-01, decor | the counter, the rug (accent 1), mirrored desk plants | as built | desks x -2.20 to 2.20, z -2.50 to -1.39 | 0° | ledge +Z | desks yes |
| | `BoxTray` (replaces the `welcome_mat`) | `paper_tray.tscn`, local scale 1.1 (1.65), label "Received Tray", `variable_key = "boxes_delivered"` | PRP-01 container | C3 count, on the room's centre line | (0, 0.8825, 0.25) | (0, 1.324, -1.625); x ±0.275, z -1.845 to -1.405 | 0° | +Z | no |
| | `BoxTray/DropSpot1`-`7` | `Node3D`, tray-local (world offset ÷ 1.65), local scale 0.6667 (world 1.1) | - | two columns, filled W, E, W, E, W, E, W: five boxes read as 3 and 2 | world offsets from (0, 1.357, -1.625): x -0.125 (odd) or 0.125 (even), y 0.176 × floor((n - 1) / 2) | five boxes: 0.48 wide, top y 1.88 | 0° | - | no |
| | `DeliveryNote` (new) | `job_card.tscn`, local scale 1.0 (1.5), `Title` and `Text` empty | decor | the open delivery note the count answers; frames the tray on the west | (-0.40, 0.8825, 0.3667) | (-0.60, 1.324, -1.45); leans back to z about -1.81 | 0°, -40° about X | +Z, tilted to the camera | no |
| | `BoxToken` (moved) | `parcel_token.tscn`, local scale 0.7333 (1.1), endless, kraft, `Text` blank, label "Empty Box" | PRP-01 | C3 supply, frames the tray on the east | (0.40, 0.8825, 0.30) | (0.60, 1.324, -1.55); x 0.485 to 0.715, z -1.64 to -1.46 | 0° | +Z | no |
| `Piers` (0, 0, 1.4), 1 (kept) | `PierLeft`, `PierRight` | `office_pier.tscn` | decor | frame the rug and counter | (∓3.0, 0, 0) | x ±2.71 to ±3.29, z 1.11 to 1.69, 4.30 tall | 0° | - | yes |
| `BackStock` (4.90, 0, -4.65), 1.5 (kept) | rack, `StockBox1`-`6`, `FilingCabinet`, `CabinetPlant` | as built | STO-02, STO-01 | back stock (accents 2 and 3) | as built | rack x 3.98 to 5.82; cabinet x 5.79 to 6.64, z -2.47 to -1.73 | as built | as built | yes (boxes' bodies off) |
| `CubicleRear` (4.30, 0, -2.10), `CubicleFront` (4.30, 0, 0.05), 1.5 (kept) | `Workstation` | `cubicle_workstation.tscn` | decor | the two cubicles; the front one is the forms desk | (0, 0, 0) | x 3.13 to 5.39; z -3.56 to -1.46 and -1.41 to 0.70 | 0° | +Z | yes |
| `FormsDesk` (4.30, 0, 0.05), 1 (new) | `FormTray` (moved from `IntakeTable`, caption deleted) | `form_tray.tscn`, scale 1.35, label "Forms Tray", `variable_key = "visitor_forms"`, `CountPlate` hidden; scene `DropSpot1`-`5` plus floor-owned `DropSpot6`, `DropSpot7` (as built) | PRP-01 | C2 container, on the front cubicle's ledge, east of the pier sight line | (0.25, 1.324, 0.375) | (4.55, 1.324, 0.425); x 4.14 to 4.96, z 0.23 to 0.62 | 0° | +Z | `Body/FrontCollision` recentred on the desk front: world centre (4.55, 0.55, 0.68), world size 0.82 × 0.5 × 0.02 |
| | `FormToken`-`FormToken4` (moved) | `form_token.tscn`, scale 1.5, finite, label "Leftover Form" | PRP-01 | C2 supply 1, stacked west of the tray | (-0.35, 1.324 + 0.012 n, 0.375), n = 0-3 | (3.95, 1.324-1.36, 0.425); x 3.845 to 4.055, z 0.275 to 0.575 | 0° | up | no |
| | `FormToken5`-`FormToken7` (moved) | `form_token.tscn`, scale 1.5, finite, label "New Form" | PRP-01 | C2 supply 2, the pad of three east of the tray | (0.85, 1.324 + 0.012 n, 0.375), n = 0-2 | (5.15, 1.324-1.348, 0.425); x 5.045 to 5.255 | 0° | up | no |
| | `FormsLaptop` (new) | `laptop.tscn`, scale 1.5 | decor | the clerk's computer on the work top, between her and the tray | (0, 0.93, -0.15) | (4.30, 0.93, -0.10); x 4.02 to 4.58, z -0.315 to 0.115; clear of the desk plant (x 4.68) | 0° (screen faces the clerk) | -Z | no |
| `Coworkers` (kept) | `FrontClerk` | `random_coworker.tscn` at (4.30, 0.12, -0.75), scale 1.34, look_seed 23, `stroll_distance = 0`, `seated = true`, **`using_computer = true`**, `face_camera_when_idle` removed (as floor 3's clerks) | decor | the forms clerk, working | as built | as built | 0° | +Z | as built |
| | `RearClerk` | unchanged | decor | the second clerk | as built | as built | 0° | +Z | as built |
| `Planters`, `ArrivalCorner`, `RightCorner`, `OperationsManager` (kept) | as built | as built | decor | corners; the player starts on the lift landing | as built | see plan | 0° | - | yes |

**Delete** from the built scene: `DeliveryBay/ReamTray` (the `open_rack`, its `DropSpot1`-`7` and `Caption`), `DeliveryBay/PenBoxTray` and `StapleBoxTray` (mats, `Body` boxes, DropSpots, captions), `DeliveryBay/FolderTray/Caption`, `IntakeTable/FormTray/Caption`, `SupplyCounter/BoxTray` (the `welcome_mat`, its DropSpots and `Title`), `SupplyCounter/BoxToken2`. Replace the instances behind `ReamToken`-`5` (`paper_stack`), `PenBoxToken`-`2` and `StapleBoxToken`-`3` (`parcel_token`) with the new scenes, keeping the node names. Move `IntakeTable/FormTray` and `FormToken`-`7` under `FormsDesk`.

**`FloorObjectConfig.interactive_objects`** (30 paths, in this order; within each stack the top item first): `Props/DeliveryBay/SupplyShelf/ReamTray`, `Props/DeliveryBay/ReamToken3`, `ReamToken2`, `ReamToken`, `ReamToken4`, `ReamToken5`; `Props/FormsDesk/FormTray`, `FormToken4`, `FormToken3`, `FormToken2`, `FormToken`, `FormToken7`, `FormToken6`, `FormToken5`; `Props/DeliveryBay/SupplyShelf/PenBoxTray`, `Props/DeliveryBay/PenBoxToken2`, `PenBoxToken`, `Props/DeliveryBay/SupplyShelf/StapleBoxTray`, `Props/DeliveryBay/StapleBoxToken3`, `StapleBoxToken2`, `StapleBoxToken`; `Props/SupplyCounter/BoxTray`, `BoxToken`; `Props/DeliveryBay/FolderTray`, `FolderToken2`, `FolderToken`, `FolderToken3`, `FolderToken4`, `FolderToken5`, `FolderToken6`. The object ids (`ream_tray`, `pen_box_tray`, `staple_box_tray`, `form_tray`, `box_tray`, `folder_tray`) are unchanged from revision 4. No listed name contains "dolly", "counter", "gate", "reader" or "board"; the shelf, note, laptops, trolley, stands and clerks are not listed.

## Routes and sight lines

| Check | Result |
| --- | --- |
| Elevator | opening z 0.1 to 1.7 clear; the pallet ends 0.09 m north of it |
| Short aisle (shut on purpose) | 0.425 m between the pallet and the intake table, under the player's 0.44 m. Fails R5 on purpose (the obstacle) |
| Alternate aisle | x -3.785 to -2.20 (1.585 m) from the landing to the back aisle |
| Cross aisle | z -3.38 (trolley end; the mats are gone) to -1.965: 1.415 m |
| Back aisle | z -4.45 (shelf fronts) or -3.38 (trolley) to -2.50 (desk backs) |
| Forms desk | from the open front floor north to z 0.95 in front of the desk; the right pier (z 1.11 and more, x 3.29 or less) is 0.71 m west of the nearer spot. The `FrontCollision` panel ends at z 0.69, so the spots at z 0.95 leave the body radius plus 0.04 |
| Bay stand spot (-2.85, -4.10) | 0.23 m east of the trolley (x -3.08), 0.35 m south of the shelf front: the player fits, as revision 4's spot at x -2.86 did. Reach: every shelf row 0.40, delivered reams 0.43, pens 0.29, staples 0.42 (from the fix-round positions) |
| Gaps between groups | bay to intake table 1.415; bay to counter 1.95 behind the shelves, 1.24 diagonally from the trolley's south-east corner to the counter's back-left corner; intake table to counter 1.585; counter to cubicles 0.93; forms desk front to the right pier 0.45 (z) at x 3.29 |
| Gaps inside groups | as revision 4 in the bay: rack to trolley 0.4275, trolley to shelf 0.4275, shelf to ream stand 0.09; folder box (fix round 3: scale 0.9, turned 90°, flaps x -3.86 to -3.30, z -4.40 to -3.77, on the deck's west half south of the reams) to reams 0.018 (z) and to staples 0.018 (x), to pens 0.06 (x); reams to pens 0.17 (z); pens to staples 0.15 (z); on the ledge: leftovers to tray 0.085, tray to pad 0.085; on the counter: note to tray 0.13, tray to box 0.21 |
| Piles | reams on the shelf's open top; pens and staples side by side at the front of the middle and bottom rows (0.54 m clear above each row; from the camera about 0.3 m of each row's front shows under the board above); folders in two columns on the folder rack's open top; forms lean in the tray's slots; empties in two columns in the received tray. Seen in the mock (start and finished states) |
| Pier sight line | every forms-desk ledge item starts at x 3.845 or more, east of the 3.80 limit; the clerk's head clears it at x 3.32 against the pier's 3.29 edge. Seen in the mock |
| Board, banner, clock | the bay's tops (1.285 rack and shelf, 1.59 ream column, 1.41 trolley handle) stay below the banner (y 2.30) and the board's ledge (1.44) in projection. Seen in the mock |
| Light | dawn light from the right-rear windows; nothing taller than 0.64 m stands east of the supply shelf |
| Clear floor | about 19 m² of 124 m² usable is covered (30 m² counting the walkable rug, 39 m² with the cubicles); the front third stays open |

## Finishes

| Piece | Material | Becomes | Why |
| --- | --- | --- | --- |
| `FolderTray` (`open_rack`), `FolderStand`, `ReamStand`, `BayLamp` | sage slots | wood or `paper_warm` (as built) | keeps sage at three |
| `Trolley` | `Model/office_trolley_load` | hidden (as built) | its own load would read as counted items |
| `SupplyShelf` | `wood_warm` boards and back, `wood_ink_trim` posts; row lips tinted `kraft_body` (top), `paint_cobalt` (middle) and `paint_mustard` (bottom), each with a cream `paper_warm` wordless pictogram plate (ream, pen, staple) | as modelled | matches the folder rack once that is overridden to wood; the lip tints repeat the packaging of the row's item (added in model review), so an empty row still says which it is; no sage, so the count stays at three |
| `pen_box`, `staple_box`, `paper_ream` | their own slots (see Missing models) | as modelled | the packaging is the label |
| `BoxToken` | default kraft, `Text` blank | - | plain empties, clearly not pens or staples |
| `BoxTray` (`paper_tray`) | wood and brass | as modelled | |
| `DeliveryNote` (`job_card`) | `Title`, `Text` | empty strings | no floating text (user decision 1); the card's printed lines show it is a note |
| `FormTray` | `CountPlate` | hidden (as built) | the pile is the number |
| every container | `Caption` or `Title` `Label3D` | deleted | user decision 1; the hover name stays (`object_label`, `hide_value_readout`) |

## Style check

Mock renders (proxies for the four new models, the moved forms, the counter tray) were checked from the preview camera and the top view, in the start and finished states.

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four zones with one job and one anchor each: intake table (arrival), the trolley between its two shelves (bay), counter (focal), forms desk under the back rack (forms and stock). The cross aisle is now 1.415 m all along | 5 |
| R2 Focal point | The received tray sits exactly on the centre line under the floor board, framed by the note on the west and the empty box on the east, then the mirrored desk plants and the piers. Nothing tall in front. The tray (0.55 m) is smaller than revision 4's mat, but its two-column pile reads as 3 and 2 in the finished mock | 4 |
| R3 Alignment | Everything square on the 0.05 m grid (group origins kept from revision 4). The bay is now exactly symmetric about the trolley: stand, rack, trolley, shelf, stand, with the rack and shelf one silhouette (1.10 × 1.285). The forms desk lines up leftovers, tray and pad at an even 0.085 m. The obstacle and found folder are off-square on purpose | 5 |
| R4 Groupings | Bay: lamp, stands, rack, trolley, shelf. Intake table with laptop and plant. Counter with note, tray, empties, plants and rug. Forms desk with clerk, chair, laptop, plant, tray and both stacks | 5 |
| R5 Clearance | Routes 0.93 m or more (cross aisle 1.415, alternate 1.585, beside the counter 0.93); groups 0.4 m or more apart; wall pieces as built. Only the shut short aisle fails, on purpose | 4 |
| R6 Balance | Left: the long, low bay (1.285 to 1.59) and the intake table with the pallet. Right: the 2.13 m rack and the cabinet at the back, the two cubicles with seated clerks in the middle. Corner lamps and planters mirrored | 4 |
| R7 Restraint | Small decor per zone: zone 1 lamp, planter, table plant, log laptop (4); zone 2 lamp, open folder box (2); zone 3 rug, two plants, note (4); zone 4 cabinet plant, planter, lamp (3) plus each desk's own items. Every ream, form, folder and small box in the room is counted; the decor cartons are large, closed and taped; the delivery note is a standing card, not a loose form | 4 |
| R8 Palette | Warm wood, kraft, cream paper, brass; sage exactly three times. The new pen boxes are a muted cobalt (near the room's navy) and the staple boxes a mustard close to brass, both as product packaging; no signal red, green or teal, and not the bright attention yellow | 4 |
| R9 Storytelling | From the mock: "a supply counter being restocked: a trolley unloaded onto a folder rack and a shelf of paper, pens and staples, the leftover stacks beside them, a clerk refilling forms at her desk, the delivered boxes piling up in a tray on the counter next to the delivery note, the last drop's boxes still in the aisle" | 5 |
| R10 Readability | No captions: each item names itself by shape, colour and drawing (long cobalt pen box with a window, small mustard staple box, cream wrapped ream, manila folder, form). Every pile is on an open top, the front of a shelf row, a tray or the ledge, with nothing in front; the forms are clear of the pier. The floor board, banner, clock and emblem are unchanged. Risk: at the start the shelf rows are empty, so only the row pictograms and the hover name say which row is which | 4 |

## Missing models

For the `interactables-artist`. GLBs go in `features/world/assets/objects/`, scenes in `features/world/scenes/objects/`. Origin at the bottom centre, front +Z, low-poly storybook forms with the 0.01 `ink_outline` used by the other props, materials from the art direction (warm wood, kraft, cream paper, brass, ink). No sage, no signal red, green or teal. No `Text` labels.

| Model | Brief |
| --- | --- |
| `supply_shelf.glb` and `supply_shelf.tscn` | **Purpose:** floor 4's three-row stock shelf: the paper on the open top row, pen boxes in the middle row, staple boxes in the bottom row; each row is its own container. **Size:** 1.10 × 1.285 × 0.42, the same silhouette as the folder rack (`open_rack` at 0.9). **Form:** four square posts (0.05) in `wood_ink_trim`; three boards (0.03 thick, top faces at y 0.16, 0.70 and 1.24) and a full-height back panel in `wood_warm`; open above the top board apart from the posts' caps; a slim front lip on each board with a small cream (`paper_warm`) plate, 0.10 × 0.04, carrying an ink line pictogram (top: a wrapped ream; middle: a pen; bottom: a staple), no words. **Mesh split:** the frame (posts, back) as `supply_shelf_frame`; each board with its lip and plate as its own mesh `supply_shelf_row_1` (top), `_row_2`, `_row_3`. **Anchors:** `supply_shelf_row_1_anchor` (0, 1.24, 0), `_row_2_anchor` (0, 0.70, 0), `_row_3_anchor` (0, 0.16, 0). **Scene:** root `SupplyShelf` (`Node3D`) with `Model` (the frame mesh) and `Body/Collision` (one `BoxShape3D` 1.10 × 1.285 × 0.42 centred at (0, 0.6425, 0)) on the root; three child `Node3D`s on the row anchors named `ReamTray`, `PenBoxTray` and `StapleBoxTray`, each holding its own row mesh (so each row's visual bounds are its board, 1.10 × 0.42) and its DropSpots: `ReamTray/DropSpot1`-`5` at (∓0.015 alternating, 0.07 (n - 1), 0); `PenBoxTray/DropSpot1`-`2` at (-0.16 / 0.16, 0, 0.08); `StapleBoxTray/DropSpot1`-`3` at (-0.17 / 0 / 0.17, 0, 0.07); all unrotated, scale 1. No collision under the row nodes |
| `paper_ream.glb` and `paper_ream.tscn` | **Purpose:** a ream of bond paper in its paper wrapper, the C1 item (replaces `paper_stack` as the ream). **Size:** 0.32 × 0.07 × 0.24, flat top for stacking. **Materials:** `paper_warm` wrapper with folded, slightly creased end flaps on the two short sides; a 0.10 wide `kraft_body` band around the middle with a small ink sheet pictogram on the top and front; a thin `ink_outline`. **Silhouette:** a crisp, slightly pillowy brick, clearly a wrapped ream rather than a loose stack. **Anchor:** `paper_ream_top_anchor` (0, 0.07, 0). **Scene:** `Model` only, no collision, no label |
| `pen_box.glb` and `pen_box.tscn` | **Purpose:** a retail box of pens, a C3 item. **Size:** 0.30 × 0.06 × 0.10 (long and slim; lies flat, long side along X). **Materials:** body in a new `paint_cobalt` (muted cobalt, about #3f5f9e); a 0.12 wide cream (`paper_warm`) band around the middle with an ink pen drawing on the top and front faces; a clear window (a pale glass material, as the room's glazing) on the top face's right third showing five or six pen tips in ink and `brass`. **Silhouette:** a long, thin carton with a slight lid seam; it must read as "pens" from shape, colour and drawing together. **Anchor:** `pen_box_top_anchor` (0, 0.06, 0). **Scene:** `Model` only, no collision, no label |
| `staple_box.glb` and `staple_box.tscn` | **Purpose:** a box of staples, a C3 item. **Size:** 0.14 × 0.12 × 0.12, a near-cube. **Materials:** body in a new `paint_mustard` (muted mustard close to brass, about #c79a35, never the bright `paper_highlight` attention yellow); a 0.04 tall dark band (`wood_ink_trim`) around the middle with a cream staple drawing (a squared U) on the front and top; a lid seam 0.02 below the top. **Silhouette:** small, chunky and square, unlike the pen box in every proportion and smaller and neater than the kraft `parcel_token` empties. **Anchor:** `staple_box_top_anchor` (0, 0.12, 0). **Scene:** `Model` only, no collision, no label |

## Decisions and open questions

### Id-to-variable mapping

How the room turns a node into a variable (`room_object_finder.gd`, `room_concept_actions.gd`, `room_code_values.gd`): only listed nodes are bound, in list order; the id is the node name in `to_snake_case()`; a tray's kind is the id before `_tray`, a token's the id before `_token`; a tray accepts only its own kind; `metadata/variable_key` names the variable; a finite token moves onto the next `DropSpotN` and takes its transform; an endless supply adds a copy of its `Model` there; an empty-hand press takes back the last item placed.

| Container | Object id | Kind | `variable_key` | Start | Supplies | Expected |
| --- | --- | --- | --- | --- | --- | --- |
| `DeliveryBay/SupplyShelf/ReamTray` | `ream_tray` | `ream` | `paper_reams` | 0 | `ReamToken`-`3` on the ream stand (3 left); `ReamToken4`, `5` on the trolley (2 delivered) | 5 |
| `FormsDesk/FormTray` | `form_tray` | `form` | `visitor_forms` | 0 | `FormToken`-`4` (4 left); `FormToken5`-`7` (pad of 3) | 7 |
| `DeliveryBay/SupplyShelf/PenBoxTray` | `pen_box_tray` | `pen_box` | `pen_boxes` | 0 | `PenBoxToken`, `2` on the trolley | 2 |
| `DeliveryBay/SupplyShelf/StapleBoxTray` | `staple_box_tray` | `staple_box` | `staple_boxes` | 0 | `StapleBoxToken`-`3` on the trolley | 3 |
| `SupplyCounter/BoxTray` | `box_tray` | `box` | `boxes_delivered` | 0 | `BoxToken` beside the tray (endless) | 5 |
| `DeliveryBay/FolderTray` | `folder_tray` | `folder` | `manila_folders` | 0 | `FolderToken`, `2` (2 left); `FolderToken3`-`5` (3 delivered); `FolderToken6` (1 found) | 6 |

### Code needed

- **Held-kind tray preference (built).** While the player holds an item, E goes to the nearest tray of that item's kind within 0.5 m (`RoomFocusTargets.find_held_kind_tray`, called first in `floor_controls.gd` `_find_nearest_slot_id`). The three shelf rows share one footprint, so this is what puts a pen box on the pen row and a staple box on the staple row from the one spot at (-2.85, -4.10).
- **Stacked-row take-back (built).** Empty-handed and facing the shelf, the rows no longer tie to the first listed: `RoomFocusTargets.pick_stacked_row` sends the press to the most recently filled row (last in, first out), so an empty-hand take-back undoes the last item placed on the shelf, whichever row it went to. Inspecting a particular row empty-handed still lands on that most recent row; the hover name shows which row is focused.
- **Row metadata in the shelf scene (built).** `object_label`, `variable_key` and `hide_value_readout` for the three rows live on the row nodes in `supply_shelf.tscn` (`ReamTray`, `PenBoxTray`, `StapleBoxTray`), not as floor overrides. The shelf's single collider sits on the shelf root, so the forward ray never picks a row by accident; the nested paths (`SupplyShelf/ReamTray`) bind through `FloorObjectConfig`.
- **Pick bounds without hover labels (built, fix round 3).** Reach is now measured from `InteractableObjectSlot.get_model_bounds()`, which merges the model's meshes only and leaves out the hover prompt labels, so a container's reach box matches its model. The folder layout was re-checked against it: the C4 stand spots are (-5.49, -4.23) for the folder stand and (-4.14, -4.23) for the rack, the delivery box and the found folder.
- **Tests to update:** `test_floor_04_props.gd` (30 paths; DropSpots: 5 on `ReamTray`, 2 on `PenBoxTray`, 3 on `StapleBoxTray`, 7 on `FormTray`, 7 on `BoxTray`, 7 on `FolderTray`; no `Label3D` under any container; `FrontClerk.using_computer`) and the floor 4 part of `test_run_check_floors.gd` (new paths, same keys).

### Decisions

| Topic | Decision or question | Recommendation |
| --- | --- | --- |
| Row order on the shelf | User left top or bottom to the designer | Reams on the open top: C1 is the guided step, the column grows freely to 1.59 and is the most visible; pens middle, staples bottom, both side by side at the row front, where the camera sees about 0.3 m of each row under the board above |
| Row pictograms | Empty rows at the start have nothing to say which is which; captions are ruled out | Recommended: small cream plates with ink pictograms (ream, pen, staple), no words, modelled into the shelf. Drop them if the user counts them as labels; the held-kind preference and hover name still work |
| Delivery note text | A printed "DELIVERY NOTE" or a number on the card would be floating text, and a number would give away the answer | `Title` and `Text` empty; the `job_card`'s printed lines read as a note |
| Intake table | It no longer holds the forms, but without it the pallet blocks nothing | Keep it as the delivery-log table (laptop and plant), so the obstacle still works and zone 1 keeps an anchor |
| Which cubicle is the forms desk | The rear desk's front is 0.15 m from the front cubicle's back partition | The front cubicle: reachable from the open floor and the more visible. The rear clerk stays as built; giving her a laptop too is optional and not recommended (one working clerk marks the forms desk) |
| Form tray scale and pier | At scale 1.5 the leftover stack would sit behind `PierRight` | Tray at 1.35 and every ledge item east of x 3.80 (measured and seen in the mock). Do not move the cubicle; it would break the row with the rear cubicle |
| Received tray size | The `paper_tray` must fit the 0.446 m ledge and hold two columns of empties | Scale 1.65 with empties at 1.1. If the built tray overhangs the ledge, drop to 1.6 and empties to 1.05 |
| Guide and `.tres` wording | The guide's C3 Steps and the `.tres` instructions still say "PENS spot", "STAPLES spot" and "DELIVERED spot" (unchanged per the brief) | Ask the challenge-designer to reword them to "the pen row" and "the staple row of the supply shelf" and "the received tray"; the counts and code are unaffected |
| Asset guide and object list | The floor 4 row of `floor-asset-guide.md` and `objects.txt` describe revision 4 | Update both when the four models are built (the owners' files, not this spec) |
| C3 and the folder box | After unloading, the open folder box is the only box on the trolley | Unchanged risk: it is open, larger, full of folders and on the trolley, not near the received tray |
| Shell UID warning | `room_shell_arched.tscn:14` logs an invalid-UID warning; shared shell | Not a floor 4 fix: the shell owner re-saves the shell |
