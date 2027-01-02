# Floor 4: Supply Counter, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_04_supply_counter.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`, which also places the `RunConsole` at (0, 0, 2.10)), `lighting_dawn.tscn` (`LightingDawn`: rainy dawn, lilac light from the right-rear windows, warm lamps), `PreviewCamera` (keep as is). No `Flicker` |
| Theme | `features/world/resources/office/themes/floor_04_supply_counter.tres` (walls pale sage plaster #dee0cb, terracotta quarry tiles #8a6856 / #785747, grout #4d382e, trim sage #78965c) |
| Concept | "Running Low", no captions (unchanged). **Revision 8** turns the two challenge shelves into one **metal stock wall centred on the back wall**, under the floor board and directly behind the counter clerk: a matched pair of new 1.65 × 1.90 × 0.55 m steel `stock_shelving` units (folder shelf west, three-row supply shelf east), a stand at each end, and the trolley parked parallel in front of them. The long counter and the forms desk move 0.85 m toward the camera to make room. The reserve rack moves to the back left under the clock, and the forms cabinet moves to the back right under the emblem, so three tall pieces stand along the back wall, left, centre and right. The intake table becomes a new steel-framed packing `workbench` with the same footprint |
| Status | **Revision 9: approved by the user and built (2027-01-01).** The four holders (`paper_cart`, `pen_display_tray`, `staple_bin_rack`, `folder_rack`) and the rebuilt tokens are in the scene. **Revision 9 fix round 1 is proposed** (see that section): it re-spaces the holder row, darkens the folder rack, brightens the folders, and briefs a pen cup for the pen tray (needs Blender) |
| Test | `features/world/tests/unit/objects/test_floor_04_props.gd` (positions, stands, shelf meshes, spans, counts and finishes change: see "Props test changes"), `features/gameplay/tests/integration/test_run_check_floors.gd` (floor 4 part: its stand spot changes to (0.25, 0, -3.95)), `features/world/tests/unit/test_object_highlight_readout.gd` |

## Revision history

| Revision | What changed | State |
| --- | --- | --- |
| 1-3 | Lettered bins and a TOTAL display (1); the player stacks every item, with labelled trays and four folder shelves (3) | Superseded |
| 4 | Delivery bay, floor mats, captions on every container, Round 2 cubicles with seated clerks | Superseded |
| 5 | No captions; `supply_shelf` with three rows; new `paper_ream`, `pen_box`, `staple_box`; `paper_tray` received tray with a `job_card` note | Built 2026-12-28 |
| 6 | Per-line Enter confirms. The paper shelf starts with the 3 leftover reams (`start_tray` "ream_tray"); the 2 delivered reams sit on the ream stand | Built 2026-12-31 |
| 7 | One `reception_counter` on a cream rug with the counter clerk behind it; the forms clerk at a `registration_desk` in line with it; sage on the bay lamp, counter panels and cabinet | Built 2026-12-31 |
| 7 amendment | No piers. The delivery bay became a straight row (folder stand, folder rack, supply shelf, ream stand) on the back-left wall with the trolley parked parallel in front of it, on the left axis x -4.40; the back rack moved onto the forms axis x 4.50 | Built 2026-12-31 |
| 7 fix rounds 1-3 | (1) A front row: a plant table on each side of RUN at (∓3.0, 0, 2.1). (2) The intake table became a bare bench with one closed carton, and a receiving desk (`office_desk`, ledge to the lift) logs deliveries. (3) The receiving desk moved to (-4.45, 0, 2.1), by the lift exit | Built 2026-12-31 |
| **8 (this spec)** | The user (2027-01-01): "make the shelves larger and change the design" (the supply shelf and the folder shelf, metal stockroom shelving, about 1.5×); "also change the work table, make it look like it is a work table"; "also put the supply shelf in the center. its so random that they are on the side." **Shelves:** both become one new `stock_shelving` model (1.65 × 1.90 × 0.55, grey steel, plain colour label strips), as a matched pair centred on x 0 against the back wall, under the floor board and behind the counter clerk. The trolley, stands and stand spots move with them. **Counter and forms desk:** both move 0.85 m toward the camera (z -2.0 → -1.15), with their clerks, so the trolley fits behind the counter clerk. **Back wall:** the reserve rack (`BackStock`) moves to the back left, centred under the clock (x -5.00); the forms cabinet moves to the back wall under the emblem (x 4.90); the bay lamp keeps its world spot in the back-left corner. **Intake table:** a new `workbench` model (steel frame, thick wood top, lower shelf, pegboard rail with tools) replaces `work_table`, with the same footprint and collision, moved 0.05 m west onto the left axis (x -4.45). **Kept:** every object id, node path of every container and token, variable key, tray kind, supply count, the 30 `interactive_objects`, the obstacle, the receiving desk, the front row, and the accent | Approved by the user and built 2027-01-01, pending review |
| **8 fix round 1 (this spec)** | The room-critic on the built revision 8: R1 4, R2 4, R3 4, R4 4, R5 4, **R6 3**, R7 4, **R8 3**, R9 4, **R10 3**. (R6) A plant table beside the forms desk fills the empty right mid band. (R3, R5) The reserve rack moves 0.10 m off the wall and the stock wall 0.05 m toward it, so the back-wall pieces share one back line. (R8, R10) `stock_shelving` gets darker steel (new `paint_steel_warm` #7b7d74) and 0.80 × 0.06 label strips, with its lips hanging 0.08 below each deck. See "Revision 8 fix round 1" | Built |
| **8 fix round 2 (this spec)** | The user (2027-01-01), from the in-game player camera: "it looks off, fix how it's placed". Placement only. The trolley leaves the counter clerk's back and parks in front of the supply unit, handle east. The folder delivery box is set down on the floor in front of the folder unit. The stands move in to x ±2.00, lining up with the floor board's edges. Four storage bins go on the units' empty deck 4. The workbench moves 0.25 m west against the pallet (one unpacking station), and the receiving desk moves onto the same axis (x -4.70). See "Revision 8 fix round 2" | Built |
| **8 fix round 3 (this spec)** | The room-critic on fix round 2, from the PreviewCamera and both player cameras: R1-R8 4, **R9 3**, **R10 3**. (R10) The open folder box moves west, out from behind the counter clerk's head, and C4 gets a separate box stand. (R9) Closed decor cartons go on the decks that are not challenge rows: the folder unit's decks 1 and 2, and the top deck of both units. The filing cabinet moves 0.05 m back onto the stock wall's back line. See "Revision 8 fix round 3" | Being built |
| **8 fix round 4 (this spec)** | The user (2027-01-01): "add a chair to the receiving desk and put the working table on the wall instead of the boxes … fix the spacing, it seems like there are more spaces on the right". Changes: a chair at the receiving desk; the workbench against the west wall, pegboard to the wall; the pallet parked in front of it, on the receiving desk's axis; the reserve rack to the back right; the filing cabinet to the right wall's pier; the forms plant table to the right wall's front pier. See "Revision 8 fix round 4" | Built |
| **8 fix round 5 (this spec)** | The room-critic on rounds 3-4 as built: **R5 3** (the cabinet on the right pier pinched the forms desk's end to 0.22 m), **R6 3** (the back left became a bare 4 × 3 m block). The cabinet and its plant move to the back-left wall under the clock. The bay lamp moves to the freed right pier, which also keeps one sage accent on each side. See "Revision 8 fix round 5" | Built |
| **9 (this spec)** | The user (2027-01-01): players cannot tell the reams, pens, staples and folders apart on the big steel shelves. Direction approved: the challenge-designer's combined proposal. Each variable gets its own recognisable holder, side by side at counter-reading height: `paper_cart`, `pen_display_tray`, `staple_bin_rack`, `folder_rack`. The ream, pen-box and staple-box tokens are rebuilt bigger and more distinct. One steel unit stays as back-wall stock decor. Node paths, ids, keys, counts and C1-C4 play are unchanged. See "Revision 9" | Approved by the user and built 2027-01-01 |
| **9 fix round 1 (this spec)** | The room-critic on the built Revision 9: **R3 3**, **R9 3**, **R10 3**, the rest 4. The reams and staples read clearly; the folders and the pen holder do not. The row is re-spaced with even 0.2 m gaps around a framed empty centre. The folder rack's wood is overridden to dark `wood_ink_trim` and the folders get a brighter manila. The pen tray gets a pen cup (needs Blender; no existing scene says "pens"). The cabinet plant is removed (it touched the banner). See "Revision 9 fix round 1" | Built |
| **9 fix round 2 (this spec)** | The room-critic on fix round 1 as built: **R5 3** (the reserve rack 0.14 m from the back-right planter), **R10 3** (the delivered folders sank out of sight inside the open floor box). The folder box becomes a closed carton with the 3 folders stacked on its lid; the reserve rack moves 0.15 m west. The user (2027-01-01) adds: the 4 leftover visitor forms start already stacked in the forms tray (`start_tray` "form_tray"), like C1's reams. See "Revision 9 fix round 2" | Approved by the user; checked on a mock, props test PASS apart from the planned C2 stand list change |
| **9 fix round 3 (this spec)** | The user (2027-01-01): "the forms look broken". The leftover forms are authored standing on the tray's drop spots (as bind seats them) instead of lying flat through the slot wires, and the tray moves 0.03 m back off the desk's front rim. See "Revision 9 fix round 3" | Built 2027-01-01 |

## Story

**After the morning rush, the supply counter restocks from the morning's delivery. Behind the long counter, the clerk logs what came in with the stock wall at her back, and the delivery trolley is pulled up to the steel shelves behind her to be unloaded onto them. The forms clerk at the next desk refills the visitor-form tray. The last drop is still being unpacked at the packing bench by the lift, and its pallet blocks the short aisle beside it.**

**Accent colour:** sage #78965c (the theme's `theme_trim`; the kit's `cloth_sage` and `paint_sage` match it), three times, once in each third of the view: left, the bay lamp's shade (native `cloth_sage`, back-left corner); centre, the counter's six front panels (`Office_ThemeTrim.tres`); right, the forms filing cabinet (native `paint_sage`), now on the back wall under the emblem. The new shelving and workbench add no sage: they are grey steel, wood, kraft and rubber. The label strips use the product colours that are already on the packaging (cobalt pens, mustard staples, kraft paper and folders); they are colour codes, not accents.

## Sources

| Source | What it requires |
| --- | --- |
| `floor-challenge-guide.md`, Floor 4 | Objective "Add deliveries to existing stock." Props: "Three-row supply shelf, forms desk, delivery trolley, received tray, folder shelf." Items: ReamTray, PenBoxTray, StapleBoxTray (shelf rows), FormTray, BoxTray, FolderTray (check_and_contain); ReamToken1-5, FormToken1-7, PenBoxToken1-2, StapleBoxToken1-3, FolderToken1-6 (removable, stackable); BoxToken (endless). Obstacle: "Boxes block the short aisle. Take the alternate aisle." Story: everything but the paper was taken down for the morning count |
| Guide C1 (Guided) | the paper shelf already holds 3 reams: Enter confirms `paper_reams = 3`; take the 2 delivered reams "from the stand beside it", stack them on top, Enter confirms `paper_reams = 5` |
| Guide C2 (Act) | "At the forms clerk's desk", 4 forms into the form tray, Enter (`visitor_forms = 4`); 3 more from the pad on top, Enter (`= 7`) |
| Guide C3 (Act) | 2 pen boxes on the pen row, Enter (`pen_boxes = 2`); 3 staple boxes on the staple row, Enter (`staple_boxes = 3`); 5 empty boxes in "the received tray on the counter", Enter (`boxes_delivered = 5`); pens and staples stay |
| Guide C4 (Explain) | 2 folders on the folder shelf, Enter (2); the 3 from the delivery box, Enter (5); the 1 "found behind the trolley", Enter (6) |
| `floor_04.tres` (unchanged) | C1 `{paper_reams: 5}`; C2 `{visitor_forms: 7}`; C3 `{pen_boxes: 2, staple_boxes: 3, boxes_delivered: 5}`; C4 `{manila_folders: 6}` |
| `floor-asset-guide.md`, floor 4 row | ENV-01, FUR-01 (counter), FUR-03 (work table: now the `workbench`), STO-01 (cabinet), STO-02 (open racks: the reserve rack, plus the new `stock_shelving`), PRP-01, OBS-01 (boxes on a pallet), OBS-02 (the trolley, as decor). Floors place object scenes, never GLBs |
| Brief (decided, not revisited) | Revision 6's C1 layout (3 leftover reams start on the paper shelf through `start_tray`; the 2 delivered reams on the stand beside it; a free stand spot within 0.5 m of both); every challenge prop, supply and the obstacle; finite exact supplies (endless empties only for C3); every container but the paper shelf starts empty; each container focusable at a stand spot for the per-line Enter; object ids, variable keys and tray kinds unchanged |
| User decisions | 2026-12-31: no piers; shelving and trolleys placed cleanly and asymmetrically (squared, aligned, even gaps, grouped with intent, balanced but not mirrored). 2027-01-01: the supply and folder shelves about 1.5× larger, metal stockroom shelving, centred in the room; the work table should read as a work table; the decor back rack keeps its model |
| `interior-style-guide.md` | R1-R10 and the decor kit. R7: no decor may look like a counted prop (no loose reams, forms, folders or small boxes as decor; decor cartons stay large and closed) |

## Challenge walkthrough

Every container starts empty except the paper shelf (the 3 leftover reams). Every supply is finite and exact, except C3's endless empty box. "Stand" is a spot from which the container and its supply are both within the 0.5 m reach, measured from visual bounds, with the body (0.22) clear of every collision box. The values below are Revision 9 fix round 1's (proposed); the built Revision 9 values are in the "Revision 9" section.

| Step | Container (hover name) | Supplies, in the order used | Where the player stands |
| --- | --- | --- | --- |
| obstacle | - | - | The workbench stands against the west wall (x -6.565 to -5.335; 0.285 m from the wall) and the pallet is parked in front of it (x -5.3075 to -4.0925; 0.0275 m from the bench). Both gaps are under the player's 0.44 m, so the short way north from the lift is shut. Take the alternate aisle north (x -4.0925 to -2.40, 1.69 m, between the pallet and the counter's west end) into the open back of the room, then east to the holder row (fix round 4) |
| C1 | `SupplyShelf/ReamTray` (hover name unchanged), the paper cart at (2.55, 0, -4.60) | `ReamToken`-`3` start on the cart's `DropSpot1`-`3` (y 0.85 to 1.03); Enter confirms 3. `ReamToken4` on `ReamToken5` on the ream stand (3.25, -4.66) go onto `DropSpot4`, `5`; Enter confirms 5 | **C1_STAND (2.95, -4.05)**, between the cart and the ream stand: cart 0.32, delivered reams 0.43. Reams sit at (+0.30, -0.53) from the spot |
| C3, unloading | `SupplyShelf/PenBoxTray` (the pen display tray at (1.80, 0, -4.55)) and `StapleBoxTray` (the staple bin rack at (1.00, 0, -4.51)) | `PenBoxToken`, `2` (x 1.60) and `StapleBoxToken`-`3` (x 1.20) on the trolley's north edge; Enter after each row | **BAY_STAND (1.40, -3.95)**, in the unloading aisle with the two holders behind and the trolley in front: staple bins 0.40, pen tray 0.44, staples 0.32, pens 0.31. The lots keep their (∓0.20, +0.35) offsets from the spot |
| C3, count | `SupplyCounter/BoxTray` ("Received Tray"), on the counter's centre line | `BoxToken`: the endless empty box 0.60 m east of the tray. Enter confirms 5 | (0.45, -0.45), on the rug in front of the counter (moved 0.85 m with the counter, same relation) |
| C2 | `FormsDesk/FormTray` ("Forms Tray") | 1. `FormToken`-`4`, 0.75 m west of the tray; Enter confirms 4. 2. `FormToken5`-`7`, 0.75 m east; Enter confirms 7 | (3.75, -0.45) and (5.25, -0.45) (moved 0.85 m with the desk, same relation) |
| C4 | `DeliveryBay/FolderTray` (hover name unchanged), the folder rack at (-1.00, 0, -4.61) | 1. `FolderToken2` on `FolderToken` on the folder stand (-1.80, -4.66). 2. `FolderToken3` on `4` on `5`, flat in the open box on the floor in front of the rack (-1.05, -4.05). 3. `FolderToken6` on the floor behind the trolley's west end (0.50, -3.75) | **C4_LEFTOVER_STAND (-1.55, -4.10)**: rack 0.42, stand folders 0.355. **C4_BOX_STAND (-0.50, -4.05)**: rack 0.45, the box's top folder 0.40. **C4_FOUND_STAND (0.10, -3.95)**: found folder 0.22; the player carries it to the rack |

The Explain answer is still visible in the room: for the folders, the stand (left), the floor box (delivered) and the floor behind the trolley (found); for the paper, the cart (left) and the stand (delivered). The pens and staples are parked on the trolley right in front of their two holders. An empty-hand press on a container takes back the last item placed. An empty-hand press on a container takes back the last item placed. Nothing is cleared between lines.

## Room measurements

From `measure_room.gd -- 4` and `measure_objects.gd` (2026-12-31, re-checked 2027-01-01). Metres; +Z faces the camera. The shell is unchanged.

| Item | Value |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45; tile top y 0.01 |
| Usable area | x -6.60 to 6.60 (heater covers; the props test uses the wainscot, ±6.85), z -4.92 (back pilaster feet) to 4.45 |
| Entrance | the elevator in the left wall, z 0.1 to 1.7, the only entrance (the gap between `Left_Segment02` and `Left_Segment01`, filled by the lift doors). Lift landing kept clear: x -6.85 to -5.45, z 0.1 to 1.7 |
| Left wall | windows (not doors) at z -3.87 to -1.53 and 2.45 to 3.47, heater covers x -6.85 to -6.60; pilaster feet (x -7.02 to -6.72) at z -1.10 to -0.60 and -4.75 to -4.25 |
| Right wall | windows at z -3.82 to -2.68, -1.57 to 1.17, 2.28 to 3.42, with heater covers x 6.60 to 6.85; pilaster feet (x 6.72 to 7.02) at z -4.75 to -4.25, -2.38 to -1.88, 1.48 to 1.98 |
| Back wall | solid to y 4.20 (wainscot face z -5.05); high windows only; pilaster feet x ±2.85 to ±3.35 and ±6.50 to ±7.00, z -5.22 to -4.92. Pieces with their backs at z -4.87 clear the feet. Nothing stands on the back wall between x -2.85 and 2.85 |
| Back-wall decor | floor board x ±2.21, y 1.44 (ledge) to 4.32; banner x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; emblem x 4.20 to 5.64, y 2.28 to 3.72; double sconces x ±2.71 to ±3.49, y 2.60 to 3.07 |
| Shell props | `RunConsole` x -0.34 to 0.34, z 1.78 to 2.42, 1.19 tall. No shell planters or living wall |
| Camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. Something at depth z hides a point behind it at height h and depth z₀ only if it is taller than h + 1.153 × (z − z₀) |
| Player reach (code) | a prop is usable within 0.5 m horizontally of its visual bounds, or 0.85 m when the forward ray at 0.35 or 0.75 m hits its collider. Body radius 0.22. Holding an item, the nearest tray of its kind within 0.5 m wins |

### Object sizes

| Model | Native w × h × d | As placed | Notes |
| --- | --- | --- | --- |
| **`stock_shelving` (new)** | 1.65 × 1.90 × 0.55 | 1.0, both units | deck tops at y 0.12, 0.58, 1.04, 1.50, 1.86; collision 1.65 × 1.90 × 0.55 at y 0.95. See "Missing models" |
| **`workbench` (new)** | 1.62 × 0.93 × 0.82 (top at 0.62) | 1.5 in `IntakeTable`, turned 90°: 1.23 along X × 2.43 along Z, top y 0.93, rail top y 1.40 | collision the same as `work_table`'s: 1.62 × 0.64 × 0.82 at y 0.32 (2.43 × 0.96 × 1.23 placed). See "Missing models" |
| `work_table` (replaced here only) | 1.618 × 0.638 × 0.818 | - | floors 5 (`Dispatch/DispatchTable`, `OrdersDesk/Desk`) and 7 (`RecordsTable/WorkTable`, `ReconTable/TableLeft`, `TableRight`) keep it unchanged |
| `supply_shelf` (old GLB, retired on this floor) | 1.10 × 1.285 × 0.42 | - | `supply_shelf.tscn` is kept and re-pointed at `stock_shelving.glb` (see "Missing models") |
| `open_rack` | 1.23 × 1.43 × 0.47 | 1.5 (reserve rack, 1.84 × 2.13 × 0.70) | the folder shelf no longer uses it |
| `reception_counter` | 3.20 × 0.605 × 0.56 | 4.80 × 0.91 × 0.84 (1.5) | unchanged |
| `registration_desk` | 1.60 × 0.61 × 0.56 | 2.40 × 0.92 × 0.84 (1.5) | unchanged |
| `office_chair` | 0.54 × 0.80 × 0.52 | 1.5; collision reaches 0.42 behind its origin | unchanged |
| `office_trolley` | 0.56 × 0.94 × 1.00 | 1.5, turned 90°: collision x -0.78 to +0.72 about its origin (handle west), z ±0.42; deck x ±0.66, z ±0.36, top y 0.3075 | unchanged |
| `filing_cabinet` | 0.50 × 1.12 × 0.57 | 0.75 × 1.68 × 0.855 (1.5) | drawers +Z |
| `side_table` | 0.416 cube | 1.0 | the two stands |
| `cardboard_box` | 0.478 × 0.358 × 0.379 | 1.0 (shelf carton, back-rack cartons, bench carton) | collision off on every decor carton |
| `paper_ream`, `pen_box`, `staple_box`, `file_folder` | 0.32 × 0.07 × 0.24; 0.30 × 0.06 × 0.10; 0.14 × 0.12 × 0.12; 0.352 × 0.267 × 0.045 | 1.0, 1.0, 1.0, 0.85 flat (0.30 × 0.038 × 0.227) | unchanged |
| `paper_tray`, `parcel_token`, `job_card`, `form_tray`, `form_token`, `table_plant`, `pallet`, `floor_lamp`, `floor_planter`, `rug`, `laptop`, `office_desk`, `cardboard_box_open` | as revision 7 | as revision 7 | unchanged |

## Top-down plan

One character is 0.25 m; column i is centred on x = -7.0 + 0.25 i (x 0 is column 28); each row's z is on the right. Back wall at the top, camera at the bottom. Generated from the Layout footprints (`plan_r8.gd`, scratch folder), so small pieces are rounded to whole characters. `.` outlines zones 1-4 (where no piece covers the outline); `+` marks the walkthrough's stand spots. Containers are shown as the room starts.

```text
#########################################################  z -5.13 (wall)
# ...RRRRRRR...   ..................... ............ppp #  z -4.88
# ff RRRRRRR  .   .vl 111111 333333 rd. .      BBB  ppp #  z -4.63
# ff RRRRRRR  .   .   111111 33a333   . .      BBB  ppp #  z -4.38
#             .   .  +             +  . .      BBB      #  z -4.13
#             .   .     k  + +        . .               #  z -3.88
wh            .   .      TbbTns       . .              hw  z -3.63
wh            .   .      TbbTTT       . .              hw  z -3.38
wh            .   .      TbbTTT       . .              hw  z -3.13
wh            .  ........TTTTTT..........              hw  z -2.88
wh            .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -2.63
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -2.38
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -2.13
wh      PIIII .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -1.88
wh      PmmmI .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -1.63
# XXXXX PmmmI .  .~DgDDDDDDDcDDDDDDDgD~.. KKKKcKKKK    hw  z -1.38
# XXXXX PmmmI .  .~DDDDDDDDMMMDDDDDDDD~.. KKKFFFKKK    hw  z -1.13
# XXXXX PIIII .  .~DDDDDDDjMMMeDDDDDDD~.. KoKFFFKuK    hw  z -0.88
# XXXXX PCCCI .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.63
# XXXXX PCCCI .  .~~~~~~~~~~~~+~~~~~~~~..  +     +     hw  z -0.38
# XXXXX PIIII .  .~~~~~~~~~~~~~~~~~~~~~................hw  z -0.13
L       PIIII .  .......................               hw  z +0.12
L       PIIII .                                        hw  z +0.37
L  @          .                                        hw  z +0.62
L             .                                        hw  z +0.87
L             .                                        hw  z +1.12
L             .                                         #  z +1.37
L             .                                         #  z +1.62
#       OOOOOO.ttt         QQQ         ttt              #  z +1.87
#       OOcOOO.ttt         QQQ         ttt              #  z +2.12
#       jOOOOO.ttt         QQQ         ttt             hw  z +2.37
wh            .                                        hw  z +2.62
whfff         .                                     fffhw  z +2.87
whfff         .                                     fffhw  z +3.12
wh            .                                        hw  z +3.37
# ppp         .                                     ppp #  z +3.62
# ppp         .                                     ppp #  z +3.87
# ppp         .                                     ppp #  z +4.12
# .............                                         #  z +4.37
=========================================================  open front edge, z 4.45
```

| Mark | Piece |
| --- | --- |
| `#` `w` `h` `L` `=` | wall; window; heater cover; elevator opening (the only entrance); open front edge |
| `.` | zone outlines: 1 arrival, receiving and reserve (left), 2 stock wall (back centre), 3 supply counter (centre), 4 forms desk (right) |
| `@` | the player's start on the lift landing (`OperationsManager`, unchanged) |
| `X` | the obstacle: pallet with three cartons (OBS-01), unchanged |
| `I` `P` `m` `C` | zone 1: the packing workbench (new `workbench`, turned 90°, centred on x -4.45), with `P` its pegboard rail on the west edge facing the aisle, `m` its cutting mat, `C` the closed carton from the last drop |
| `O` `c` `j` (front left) | zone 1: the receiving desk with its laptop and docket (fix round 3, unchanged) |
| `R` `f` (back left) | zone 1: the reserve rack (`open_rack` 1.5, wood, six closed cartons) centred under the clock; the bay lamp (sage, accent 1) in the corner |
| `v` `l` `1` `3` `a` `d` `r` | zone 2, along the back wall from west to east, centred on x 0: folder stand with `l` the 2 leftover folders; folder unit (C4, deck 3); supply unit (C1 deck 3, C3 decks 2 and 1) with `a` the 3 leftover reams; ream stand with `r` the 2 delivered reams |
| `T` `b` `n` `s` `k` | zone 2: the trolley parked parallel in front of the pair, centred on their joint (x 0), handle west; on it, the open delivery box with 3 folders (west half, in front of the folder unit), 2 pen boxes and 3 staple boxes (east half, in front of the supply unit); `k` the found folder on the floor behind the trolley's handle end |
| `~` `D` `q` `c` `g` | zone 3: cream rug; the long counter (sage front panels, accent 2); the counter clerk in her chair; her laptop; desk plants |
| `j` `M` `e` | zone 3, along the counter front: delivery note; received tray (C3) on the centre line; endless empty-box supply |
| `K` `o` `F` `u` `q` `c` | zone 4: forms desk; along its front: 4 leftover forms, form tray (C2), pad of 3 new forms; the forms clerk in her chair; her laptop |
| `B` `p` | zone 4: forms filing cabinet with a plant (sage, accent 3) on the back wall under the emblem; back-right planter |
| `Q` `t` | the RUN console on the centre line; the front row's two plant tables at x ∓3.0 (fix round 1) |
| `f` `p` (front corners) | corner floor lamps and planters (unchanged) |

## Zones

| Zone | Job | Anchor | Contents | Extent (world) |
| --- | --- | --- | --- | --- |
| 1 Arrival, receiving and reserve | step off the lift; the last drop is unpacked at the packing bench beside its pallet (the obstacle) and logged in at the receiving desk; its overflow sits on the reserve rack | the left axis: the workbench and the receiving desk on x -4.45; the reserve rack at the back under the clock | lift landing; workbench with carton, mat and pegboard tools; pallet with three cartons; receiving desk with laptop and docket; reserve rack with six closed cartons; bay lamp (back-left corner); front-left lamp and planter | x -6.70 to -3.55, z -5.00 to 4.30 |
| 2 Stock wall (C1, C3 unloading, C4) | the trolley is pulled up to the steel shelves behind the counter and unloaded onto them, on top of what was left | the matched pair of steel `stock_shelving` units centred on x 0 under the floor board, a stand at each end, the trolley parallel in front | folder stand, folder unit, supply unit with the 3 leftover reams, ream stand with the 2 delivered reams, one closed carton on the folder unit's bottom deck; trolley with the folder box, pens and staples; found folder | x -2.45 to 2.45, z -5.00 to -2.85 |
| 3 Supply counter (focal, C3 count) | the delivery count is built on the counter's centre line, where the counter clerk logs what came in, with the stock wall at her back | the one long counter on its cream rug, centred under the board and in front of the stock wall | counter, rug, counter clerk with chair and laptop, delivery note, received tray, empty-box supply, two desk plants | x -2.85 to 2.85, z -2.80 to 0.00 |
| 4 Forms desk (C2) | the forms clerk refills the visitor-form tray | the forms desk in line with the counter, the filing cabinet behind her on the back wall | forms desk (leftovers, tray, pad, laptop), forms clerk with chair, filing cabinet with a plant, back-right planter | x 3.10 to 6.70, z -5.00 to -0.20 |

**Open floor:** the lift landing and its exit corridor (1.22 m); the alternate aisle (1.435 m); the open back-left floor between the reserve rack and the workbench (2.3 m deep, the route to the stock wall); the back aisle in front of the stock wall west and east of the trolley (2.75 m deep); the 0.90 m walkway between the counter and the forms desk; the back-right floor between the forms clerk and the cabinet (1.6 m); the front third around the front row.

## Layout

Every group is a `Node3D` under `Props`. Group origins are world positions; "Local" is the child's position in the group (world = origin + group scale × local). `SupplyCounter`, `IntakeTable`, `Obstacle` and `BackStock` keep scale 1.5. `DeliveryBay` and `FormsDesk` are unscaled, so their children carry their own scale. Turns are about Y; 0° faces +Z (the camera). "Label" is `metadata/object_label`. Every container keeps its `variable_key` and `hide_value_readout`. No `Label3D` caption anywhere. Floor-owned materials are `StandardMaterial3D` sub-resources (roughness 0.9): `wood_warm`, `wood_ink_trim`, `paper_warm`, `cloth_cream_linen` #e6dbc0, plus **new** `kraft_dark` #8e6438 (the folder deck's label strip).

### Zone 2: the stock wall (`DeliveryBay`)

**`DeliveryBay` group origin moves from (-4.40, 0, -4.66) to (0, 0, -4.66)** (unscaled). The row is symmetric in its locals: stands at ±2.05, units at ±0.85 (0.05 m between the units, so the pair reads as one 3.35 m steel run; 0.167 m from each unit to its stand). Both units stand 0.06 m forward of the stands so all backs share z -4.87.

| Piece | Scene | Asset ID or decor | Purpose | Local | World centre and footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `FolderStand` | `side_table.tscn`, `side_table_body` surface 0 → `wood_ink_trim` (as built) | decor | the leftover folders' stand, west end | (-2.05, 0, 0) | (-2.05, 0, -4.66); x -2.258 to -1.842, z -4.868 to -4.452 | 0° | - | yes |
| `FolderToken`, `FolderToken2` | `file_folder.tscn` 0.85, flat, "Leftover Folder" (as built) | PRP-01 | C4 supply 1 | (-2.05, 0.42 / 0.458, 0.113) | (-2.05, 0.42 / 0.458, -4.547) | as built | up | no |
| `FolderTray` | **`stock_shelving.tscn`** (replaces `open_rack.tscn` 0.9), scale 1.0, "Folder Shelf", `variable_key` "manila_folders", `hide_value_readout`; the two `open_rack_body` overrides are removed; `Model/stock_shelving_deck_3` surface 2 (label strip) → `kraft_dark` | STO-02, PRP-01 container | C4 container, west unit | (-0.85, 0, 0.06) | (-0.85, 0, -4.60); x -1.675 to -0.025, z -4.875 to -4.325, top 1.90 | 0° | +Z | yes (the scene's own) |
| `FolderTray/DropSpot1`-`7` | `Node3D`s (kept, re-placed) | - | two flat columns on deck 3, front edge just behind the lip | basis `Transform3D(0.85, 0, 0, 0, 0, 0.85, 0, -0.85, 0, …)` (scale 1.0 parent, so 0.85 directly); origins (-0.20, 1.06, 0.13), (0.20, 1.06, 0.13), (-0.20, 1.098, 0.13), (0.20, 1.098, 0.13), (-0.20, 1.136, 0.13), (0.20, 1.136, 0.13), (-0.20, 1.174, 0.13) | world y 1.06 to 1.174, z -4.47 | flat | up | no |
| `ShelfCarton` (**new**) | `cardboard_box.tscn` (closed, taped, `Text` empty), `Body/Collision` **disabled** (Editable Children) | decor | reserve stock on the folder unit's empty bottom deck | (-1.25, 0.12, 0.08) | (-1.25, 0.12, -4.58); x -1.49 to -1.01, z -4.77 to -4.39, top 0.478 (deck 2's underside is 0.55) | 0° | label +Z | no (inside the unit's box) |
| `SupplyShelf` (with `ReamTray`, `PenBoxTray`, `StapleBoxTray`, their `Row`s and drop spots) | `supply_shelf.tscn`, rebuilt on `stock_shelving.glb` (see "Missing models") | STO-02, PRP-01 containers | C1 and C3 containers, east unit | (0.85, 0, 0.06) | (0.85, 0, -4.60); x 0.025 to 1.675, z -4.875 to -4.325, top 1.90; rows: `ReamTray` (0.85, 1.04, -4.60), `PenBoxTray` (0.85, 0.58, -4.60), `StapleBoxTray` (0.85, 0.12, -4.60) | 0° | +Z | yes (root only) |
| `ReamToken`, `ReamToken2`, `ReamToken3` | `paper_ream.tscn`, "Leftover Ream", `start_tray` "ream_tray" | PRP-01 | C1 opening stock | (0.835, 1.04, 0.20), (0.865, 1.11, 0.20), (0.835, 1.18, 0.20) | (0.835 / 0.865 / 0.835, 1.04-1.18, -4.46); the code places them on `DropSpot1`-`3` at bind anyway | 0° | +Z | no |
| `ReamStand` | `side_table.tscn`, `wood_ink_trim` (as built) | decor | the delivered reams' stand, east end | (2.05, 0, 0) | (2.05, 0, -4.66); x 1.842 to 2.258 | 0° | - | yes |
| `ReamToken4`, `ReamToken5` | `paper_ream.tscn`, "Delivered Ream" | PRP-01 | C1 supply | (2.05, 0.47 / 0.40, 0.08) | (2.05, 0.47 / 0.40, -4.58); x 1.89 to 2.21, z -4.70 to -4.46 (on the stand, 0.08 forward of its centre) | 0° | +Z | no |
| `Trolley` | `office_trolley.tscn` 1.5, `office_trolley_load` hidden (as built), turned +90°: `Transform3D(0, 0, 1.5, 0, 1.5, 0, -1.5, 0, 0, 0, 0, 1.36)` | OBS-02, decor | parked parallel in front of the pair, centred on their joint, 0.60 m off the shelf fronts | (0, 0, 1.36) | (0, 0, -3.30); collision x -0.7785 to 0.7215, z -3.7215 to -2.8785; deck x -0.66 to 0.66, z -3.66 to -2.94 | 90° | local +Z to world +X; handle west | yes |
| `FolderBox` | `cardboard_box_open.tscn` 0.9, body off (as built) | decor | the folder delivery, on the deck's west half in front of the folder unit | (-0.35, 0.31, 1.32), rotation as built | (-0.35, 0.31, -3.34); x -0.63 to -0.07, z -3.657 to -3.023 | 90° (as built) | as built | no |
| `FolderToken3`, `4`, `5` | `file_folder.tscn` 0.85, flat, "Delivered Folder" | PRP-01 | C4 supply 2; `FolderToken3` on top | (-0.35, 0.42 / 0.382 / 0.344, 1.38), rotation as built | (-0.35, …, -3.28); footprint x -0.50 to -0.20, z -3.50 to -3.27 | as built | up | no |
| `PenBoxToken`, `PenBoxToken2` | `pen_box.tscn`, "Pen Box", unturned | PRP-01 | C3 lot 1, deck's north edge in front of the supply unit | (0.20, 0.31 / 0.37, 1.05) | (0.20, 0.31 / 0.37, -3.61); x 0.05 to 0.35, z -3.66 to -3.56 | 0° | +Z | no |
| `StapleBoxToken`-`3` | `staple_box.tscn`, "Staple Box" | PRP-01 | C3 lot 2, 0.08 east of the pens | (0.50, 0.31 / 0.43 / 0.55, 1.06) | (0.50, …, -3.60); x 0.43 to 0.57, z -3.66 to -3.54 | 0° | +Z | no |
| `FolderToken6` | `file_folder.tscn` 0.85, "Found Folder", rotation as built (off-square on purpose) | PRP-01 | C4 supply 3, on the floor behind the trolley at its handle end | (-0.90, 0.03, 0.91) | (-0.90, 0.03, -3.75); footprint about x -1.08 to -0.75, z -3.99 to -3.72 | as built | up | no |
| `BayLamp` | `floor_lamp.tscn` 1.5, native sage shade (as built); **stays in `DeliveryBay`** so its path and the lamp-shade test keep working | decor | the back-left corner, framing the reserve rack; accent 1 | (-6.40, 0, 0.11) | (-6.40, 0, -4.55), unchanged in world; x -6.685 to -6.115; 0.195 from the reserve rack | 0° | - | yes |

**The supply unit's rows.** `supply_shelf.tscn` keeps its root name and its three row nodes, so `Props/DeliveryBay/SupplyShelf/ReamTray`, `PenBoxTray` and `StapleBoxTray` keep their paths, ids and metadata:

| Row | Deck | Node transform | `Row` child | Drop spots (local to the row) | Label strip (`Row/stock_shelving_deck_N` surface 2) |
| --- | --- | --- | --- | --- | --- |
| `ReamTray` | deck 3 | (0, 1.04, 0) | instance of `stock_shelving.glb` at (0, -1.04, 0), Editable Children, every mesh hidden but `stock_shelving_deck_3` | `DropSpot1`-`5` at (∓0.015 alternating, 0.07 (n - 1), 0.14): world y 1.04 to 1.32; ream fronts 0.015 behind the lip | `kraft_body` |
| `PenBoxTray` | deck 2 | (0, 0.58, 0) | at (0, -0.58, 0), only `stock_shelving_deck_2` shown | `DropSpot1`-`2` at (∓0.16, 0, 0.20) | `paint_cobalt` |
| `StapleBoxTray` | deck 1 | (0, 0.12, 0) | at (0, -0.12, 0), only `stock_shelving_deck_1` shown | `DropSpot1`-`3` at (-0.17 / 0 / 0.17, 0, 0.19) | `paint_mustard` |
| `Model` (the frame) | - | - | the root's GLB instance shows `stock_shelving_frame`, `stock_shelving_deck_4` and `stock_shelving_deck_5`, with decks 1-3 hidden | - | decks 4 and 5 keep the native blank `paper_warm` strip |

The rows have no colliders; the one `Body/Collision` is 1.65 × 1.90 × 0.55 at (0, 0.95, 0). Item fit (fix round 1 lips, hanging 0.08 below each deck top): the pen pile (2 side by side, 0.06) on deck 2 tops out at 0.64, 0.32 under deck 3's lip (0.96); the staple pile (3 side by side, 0.12) on deck 1 at 0.24, 0.26 under deck 2's lip (0.50). Five reams on deck 3 reach 1.39, 0.03 under deck 4's lip (1.42) and 0.08 under its underside (1.47); the camera ray from the top ream's front edge (0.015 behind the lip) passes under the lip at about 1.41, so every ream's front face stays visible.

### Zone 3: the counter moves 0.85 m toward the camera

**`SupplyCounter` group origin moves from (0, 0, -2.0) to (0, 0, -1.15)** (scale 1.5). Every child keeps its local transform, so every world z below is the revision 7 value + 0.85.

| Piece | World centre and footprint |
| --- | --- |
| `Counter` | (0, 0, -1.15); x -2.40 to 2.40, z -1.57 to -0.73 |
| `Rug` | (0, 0, -1.40); x -2.716 to 2.716, z -2.762 to -0.038 |
| `BoxTray` | (0, 0.90, -0.96); `Body/FrontCollision` world centre (0, 0.55, -0.715) |
| `DeliveryNote`, `BoxToken` | (-0.60, 0.90, -0.80); (0.60, 0.90, -0.85) |
| `DeskPlantLeft`, `DeskPlantRight` | (∓1.95, 0.90, -1.35) |
| `CounterChair` | (0, 0, -2.00); collision back at z -2.42, 0.46 in front of the trolley |
| `CounterLaptop` | (0, 0.90, -1.39) |
| `Coworkers/RearClerk` (outside `Props`) | (0, 0.12, -2.80) → **(0, 0.12, -1.95)** |

### Zone 4: the forms desk moves with it

**`FormsDesk` group origin moves from (4.50, 0, -2.0) to (4.50, 0, -1.15)** (unscaled); children keep their locals. `Desk` x 3.30 to 5.70, z -1.57 to -0.73; `FormTray` (4.50, 0.903, -0.935) with `FrontCollision` at (4.50, 0.55, -0.715); `FormToken`-`4` and `FormToken5`-`7` at (3.75 / 5.25, …, -0.935); `FormsLaptop` (4.50, 0.903, -1.39); `FormsChair` (4.50, 0, -2.00). `Coworkers/FrontClerk` (4.50, 0.12, -2.80) → **(4.50, 0.12, -1.95)**. The counter and forms desk again share one front line (z -0.73), one height and one clerk line.

### Back wall: reserve rack and filing cabinet

| Node | Change | World |
| --- | --- | --- |
| `Props/BackStock` | origin (4.50, 0, -4.65) → **(-5.00, 0, -4.65)**, scale 1.5. `OpenRack` and `StockBox1`-`6` keep their locals and move with it | rack x -5.92 to -4.08, z -5.00 to -4.30, 2.13 tall, centred under the clock and the banner (both x -5.00); 1.13 from the back-left pilaster foot, 0.18 from the x -3.35 foot, 0.195 from the bay lamp |
| `BackStock/FilingCabinet` | local (1.1333, 0, 1.6333) → **(6.60, 0, 0.1333)**; unturned (drawers +Z) | (4.90, 0, -4.45); x 4.525 to 5.275, z -4.8775 to -4.0225; under the emblem (centre x 4.92); 1.55 behind the forms chair, 0.57 from the back-right planter |
| `BackStock/CabinetPlant` | local → **(6.60, 1.12, 0.1333)** | (4.90, 1.68, -4.45), plant top about 2.26 |

The paths stay under `BackStock` so the tests' node paths do not change (see "Decisions" for an optional regroup).

### Zone 1: the workbench

| Node | Change | World | Collision |
| --- | --- | --- | --- |
| `Props/IntakeTable` | origin (-4.40, 0, -0.75) → **(-4.45, 0, -0.75)**, scale 1.5, onto the receiving desk's axis | - | - |
| `Props/IntakeTable/WorkTable` | **swap the instance** from `work_table.tscn` to **`workbench.tscn`**; keep the node name `WorkTable` (the obstacle check uses the path) and the transform `Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, 0, 0, 0)` (turned +90°: front +Z to world +X, the aisle side; the pegboard rail on world west, facing the aisle) | (-4.45, 0, -0.75); x -5.065 to -3.835, z -1.965 to 0.465; top y 0.93; rail top y 1.40 | the scene's own, 2.43 × 0.96 × 1.23 placed, the same box as before |
| `Props/IntakeTable/Carton` | local (0, 0.62, 0) → **(0, 0.62, 0.20)**, collision still off | (-4.45, 0.93, -0.45); x -4.81 to -4.09, z -0.735 to -0.165, on the bench's south half, clear of the mat on the north half and 0.14 from the rail | off |

### Unchanged (as built)

`Obstacle`, `Receiving` (desk, laptop, docket at (-4.45, 0, 2.1)), `FrontPlants`, `Planters`, `ArrivalCorner`, `RightCorner`, `OperationsManager` and every finish not listed below.

**No interactive node changes name or path.** `FloorObjectConfig.interactive_objects` keeps the same 30 paths in the same order. Object ids, variable keys and tray kinds are unchanged. Moving a container moves its drop spots with it.

## Counted things

- **Reams, forms, folders, pen boxes, staple boxes:** exactly 5, 7, 6, 2 and 3, all supplies, finite, with no colliders. No decor ream, form, folder or small box anywhere.
- **Empty boxes:** one endless `BoxToken`. Every decor carton (pallet 3, reserve rack 6, bench 1, folder unit 1) is large, closed and taped; the open folder box is on the trolley, 2 m from the received tray. The workbench's baked dressing is tools, tape and flattened carton sheets: nothing box-shaped and nothing paper-sheet-shaped.
- **Not counted on this floor:** chairs, laptops and plants.

## Routes and sight lines

| Check | Result |
| --- | --- |
| Elevator | opening z 0.1 to 1.7 clear; the pallet ends 0.09 m north of it (unchanged) |
| Short aisle (shut on purpose) | 0.375 m between the pallet (x -5.44) and the workbench (x -5.065), less than the player's 0.44 m; the bench still covers the pallet's whole length (z -1.507 to 0.007 inside -1.965 to 0.465) |
| Lift exit corridor | the workbench's south end (z 0.465) to the receiving desk (z 1.69): 1.22 m (unchanged) |
| Alternate aisle | x -3.835 (workbench) to -2.40 (counter's west end): 1.435 m, from the exit corridor north into the open back of the room |
| Back-left floor | reserve rack front (z -4.30) to the workbench's north end (z -1.965): 2.335 m; it leads east to the folder stand, C4_LEFTOVER_STAND and the unloading aisle's west end |
| Back aisle, west and east of the trolley | the stock wall's front (z -4.325) to the counter's back (z -1.57): 2.755 m. East: from the 0.90 m counter-to-forms-desk walkway north to the ream stand and C1_STAND |
| Unloading aisle | unit fronts (z -4.325) to the trolley's back (z -3.7215): 0.60 m, a working aisle open at both ends (x -0.78 and 0.72), not a route. BAY_STAND and C4_BOX_STAND keep the body 0.23 m clear of the trolley and 0.375 m clear of the units |
| Trolley to the counter clerk | the trolley's front (z -2.8785) to the counter chair's back (z -2.42): 0.46 m (R5's 0.4 between groups). The clerk's chair keeps 0.45 m of leg room under the counter as before |
| Counter to forms desk | x 2.40 to 3.30: 0.90 m |
| Forms clerk to cabinet | chair back z -2.42 to cabinet front z -4.02: 1.60 m |
| RUN | open floor on every side: 2.35 m to each front plant table, 1.82 m to the rug's front edge, 5.6 m to the corner lamps |
| Collision boxes (by hand; the props test must confirm) | every enabled box is inside the wainscot, clear of the pilaster feet and the lift landing, with no overlaps: stands to units 0.167; units 0.05 apart; reserve rack to the x -3.35 foot 0.18; cabinet to planter 0.57; trolley to chair 0.46. The shelf carton's and bench carton's bodies are off |
| Stand spots (by hand) | all seven spots keep the body 0.22 or more clear of every collision box (closest: C1_STAND and C4_LEFTOVER_STAND, 0.257 from the unit corners) and reach what they serve (worst: the box's top folder at 0.45) |
| Camera: the stock wall | (mock render `r8b_mock_cam.png`) the pair reads as one pale-grey steel wall centred under the board, directly behind the clerk. The trolley's load is visible above the counter clerk: she sits at z -1.95, so her head (about 1.3 m) would hide a point at height 0.31 (the deck) only if it were south of z -2.81; the deck starts at z -2.94. The counter (0.91, back edge z -1.57) hides nothing behind it at deck height or above. Every deck's items sit at the deck's front edge, so their front faces are open to the camera under the deck above |
| Camera: the trolley handle | the handle (1.41 m, x -0.78 to -0.66, z -3.72 to -2.88) hides only the folder unit's lower 0.71 m at about x -0.75 to -0.63, which is empty (its decks 1 and 2 hold nothing there; the shelf carton is at x -1.49 to -1.01). The folder pile is on deck 3 (1.06 and up) |
| Camera: the floor board | the units' top deck (1.86) and posts (1.90), with their backs at z -4.875, cover the wall up to about 1.66-1.70 behind them. The board's ledge (1.44) and the bottom 0.25 m of its blank lower field disappear behind the steel; its title and "ADDITION" (both above 2.9) stay clear. The reserve rack (2.13 at z -5.00) covers the wall to 2.07, below the banner (2.30) and clock; the cabinet and its plant (2.26) cover to about 1.74, below the emblem (2.28) |
| Camera: the workbench rail | the pegboard (1.40 m, at x -5.04) faces east toward the camera side. It hides nothing on the trolley (2.9 m behind it) or on the pallet, which lies beside it, not behind it |
| Clear floor | about 21 m² of 124 m² usable is covered by furniture (about 31 m² counting the rug): about 70 % stays clear |

## Finishes

| Piece | Material | Becomes | Why |
| --- | --- | --- | --- |
| `Counter` | 0 `counter_white`, 1 `paint_lobby_blue_light`, 2 `paint_cool_grey` | `wood_warm`, `Office_ThemeTrim.tres` (sage), `wood_ink_trim` | unchanged |
| `Rug` | 0 `cloth_sage`, 1 `paper_warm` | `cloth_cream_linen`, `wood_ink_trim` | unchanged |
| `FormsDesk/Desk` | 3 `cloth_sage` | `wood_ink_trim` | unchanged |
| `CounterChair`, `FormsChair` seats | 2 `cloth_teal` | `cloth_cream_linen` | unchanged |
| `BackStock/OpenRack` | 0 `paint_sage`, 3 `paint_sage_dark` | `wood_warm`, `wood_ink_trim` | unchanged; the reserve rack stays wood |
| `BayLamp` shade | native `cloth_sage` | kept | accent 1 |
| `FilingCabinet` | native `paint_sage` | kept | accent 3 |
| **`FolderTray` (`stock_shelving`)** | native: `paint_steel_warm` #7b7d74 steel (fix round 1; was `paint_cool_grey`), `rubber_dark` feet, `paper_warm` strips | `stock_shelving_deck_3` surface 2 → `kraft_dark` (new floor sub-resource #8e6438) | the folder deck is coded in folder kraft; its empty decks keep blank strips |
| **`SupplyShelf` rows** | native blank `paper_warm` strips | set inside `supply_shelf.tscn`: deck 3 `kraft_body`, deck 2 `paint_cobalt`, deck 1 `paint_mustard` | each row is coded in its packaging's colour, as the old row lips were |
| **`WorkTable` (`workbench`)** | native finishes (see its brief) | none | no sage, so sage stays at three |
| `FolderStand`, `ReamStand` | `side_table_body` 0 | `wood_ink_trim` | unchanged |

## Style check

Checked on the in-memory mock renders `r8b_mock_cam.png` and `r8b_mock_top.png` (box stand-ins for the shelving and the bench rail) against the built room `r8_before_cam.png` / `r8_before_top.png`. Room-critic on the built revision 7: R1 4, R2 5, R3 4, R4 4, R5 4, R6 3 (front row added since), R7 5, R8 4, R9 4, R10 4.

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four zones with one job each: arrival, receiving and reserve on the left (anchored by the left axis and the reserve rack); the stock wall at the back centre (the steel pair); the counter on its rug (focal); the forms desk with its cabinet (right). The stock wall and the counter are stacked on the centre line with the trolley between them: they touch (the rug's back edge is 0.12 from the trolley) because the stock wall is the counter's backdrop, like a real supply counter | 4 |
| R2 Focal point | The counter, its clerk and the received tray sit on the centre line under the board, now with a centred steel stock wall framed by its two stands behind them, and the board above both. Nothing tall stands between the counter and the camera except RUN (low on screen) | 5 |
| R3 Alignment | The centre line carries the board, the stock wall (symmetric about x 0: stands ±2.05, units ±0.85), the trolley, the clerk, the received tray and RUN. The left axis x -4.45 carries the workbench and the receiving desk. The reserve rack is centred under the clock and banner (x -5.00) and the cabinet under the emblem (x 4.90). All backs share z -4.87; both desks share z -0.73. Every origin is on the 0.05 grid. The obstacle and the found folder stay off-square on purpose | 5 |
| R4 Groupings | Stock wall: stands, matched units, shelf carton, trolley with each lot in front of its unit. Counter: rug, clerk, chair, laptop, note, tray, empties, plants. Forms desk: clerk, chair, laptop, tray and stacks, cabinet and plant behind. Arrival: workbench with carton, mat and tools beside its pallet; receiving desk; reserve rack with the corner lamp | 5 |
| R5 Clearance | Every route is 0.90 m or more (alternate aisle 1.435, walkway 0.90, back aisles 2.3 m or more). Groups are 0.4 m or more apart (trolley to chair 0.46). Wall pieces sit 0.05 off the pilaster-foot line. Two deliberate exceptions: the shut short aisle (the obstacle) and the 0.60 m unloading aisle, a working aisle open at both ends | 4 |
| R6 Balance | Three tall pieces spread along the back wall: the reserve rack on the left (2.13, wood), the steel stock wall in the centre (1.90, pale grey, widest), the cabinet with its plant on the right (2.26, sage), each with low pieces between. In the middle band, the busy low left (pallet, workbench) balances the forms desk and clerk on the right; the counter is now 0.85 m further forward, so the front third reads fuller than in revision 7 (the critic's R6 note), with the front row ahead of it | 4 |
| R7 Restraint | Small decor per zone: zone 1 bench carton, receiving laptop, docket, lamps and planter (the reserve rack's cartons are inside the rack); zone 2 the open folder box and one shelf carton (2); zone 3 two desk plants, note, laptop (4, plus the rug); zone 4 laptop, cabinet plant, planter (3). The stock wall is nearly bare on purpose: its empty decks are the story ("running low"). About 70 % of the floor is clear. No decor looks like a counted item | 4 |
| R8 Palette | Warm wood, kraft, cream linen, brass and ink, plus the steel's warm mid grey (`paint_steel_warm` #7b7d74, fix round 1), which reads as stockroom metal against the pale sage wall without competing with the sage accent. Sage exactly three times, left, centre and right. Cobalt and mustard appear on the packaging and the matching label strips only | 4 |
| R9 Storytelling | "A supply counter being restocked: a clerk at a long counter logging the delivery, with the steel stock shelves at her back and the delivery trolley pulled up to them; a second clerk refilling the forms tray; the last drop being unpacked at a packing bench by the lift, its pallet still in the aisle" | 5 |
| R10 Readability | Every pile sits at a deck's front edge, on the trolley or on a desk front, with nothing in front of it; the trolley's load sits above the clerk's sight-line shadow. The board's title and word, the banner, the clock and the emblem stay clear; the steel covers only the board's ledge and blank lower strip. Risks: the five reams under deck 4 show their front faces rather than their top (0.03 m under deck 4's lip after fix round 1); the pens and staples on the trolley are small at the overview (about 15 px), as built | 4 |

Expected average: about **4.4**.

## Revision 8 fix round 1 (for the set-dresser)

The room-critic scored the built revision 8 R1 4, R2 4, R3 4, R4 4, R5 4, **R6 3**, R7 4, **R8 3**, R9 4, **R10 3**. This round fixes the three scores under 4. Positions are checked by hand against `measure_room.gd -- 4` (2027-01-01: back wainscot face z -5.05, back pilaster feet x ±2.85 to ±3.35 and ±6.50 to ±7.00 with front face z -4.92, right heater covers x 6.60 to 6.85). Nothing interactive is added.

### R6: a plant table beside the forms desk

The right mid band (from the forms desk to the front-right planter) was empty, so the room read left-heavy against the pallet, workbench and receiving desk. **Chosen: the critic's side table with a plant, at the forms desk's east end.** The alternative (moving the back-right planter to the front right) is rejected: the front-right corner already has a planter and a lamp, so it would double up there, leave the back-right corner bare and only move the empty patch. The side table repeats the front row's plant tables (fix round 1) and R4's "a side table beside a desk".

| Node | Scene | Transform (local to `Props/FormsDesk`, origin (4.50, 0, -1.15), unscaled) | World centre and footprint | Turn | Collision |
| --- | --- | --- | --- | --- | --- |
| `Props/FormsDesk/SideTable` (**new**) | `side_table.tscn`, Editable Children; `Model/side_table_body` surface 0 (`paint_sage_accent`) → `wood_warm` (the floor's sub-resource), as on `FrontPlants` | `Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, 1.6, 0, 0)` | (6.10, 0, -1.15); x 5.788 to 6.412, z -1.462 to -0.838, top y 0.60, centred on the desk's z | 0° | yes (the scene's own, 0.63 × 0.63) |
| `Props/FormsDesk/SidePlant` (**new**) | `table_plant.tscn` | `Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, 1.6, 0.6, 0)` | (6.10, 0.60, -1.15), top about 1.19 | 0° | no |

x is 6.10 rather than the critic's 6.05 so the table keeps a clean 0.09 m gap from the desk's end (x 5.70) instead of 0.04.

| Check | Result |
| --- | --- |
| Right wall | 0.19 m to the heater cover (x 6.60, window z -1.57 to 1.17); 0.44 m to the wainscot (6.85) |
| Forms desk | 0.088 m from its east end, on its centre z: it reads as part of the desk group |
| C2 stand (5.25, -0.45) | 0.54 m in x from the table's box: the body (0.22) is clear, and the pad (`FormToken5`-`7` at x 5.25) and tray are untouched. C2 stand (3.75, -0.45) is 2 m away |
| Player path | the strip between the desk's east end and the right wall (0.90 m) closes to 0.19 m. It only led to the back-right floor and the cabinet (decor), which stay reachable by the 0.90 m walkway between the counter and the forms desk and along the back. No stand spot or container needs it |
| Cabinet, planters | 2.6 m to the cabinet's front (z -4.02); 4.6 m to the front-right planter |
| Camera | 1.19 m tall at z -1.15 against the right windows; it hides only floor behind it (to about z -2.2, at x 5.8 to 6.4), where nothing stands |
| Sage | the side table's sage top becomes `wood_warm`; the plant is foliage, like the other plants. Sage stays at three (bay lamp, counter panels, cabinet) |
| R7 | zone 4 small decor: laptop, cabinet plant, planter, plant table (4) |

### R3 and R5: one back line

The reserve rack's back sat at z -5.00, almost on the wainscot (-5.05), while the stock wall's backs were at -4.875. The rack moves 0.10 m toward the camera and the stock wall 0.05 m toward the wall, so the back-wall pieces line up 0.125 to 0.15 m off the wainscot. The stands (-4.868) and the cabinet (-4.8775) are within 0.06 m of that line and stay put.

| Node | Change | World |
| --- | --- | --- |
| `Props/BackStock` | origin (-5.00, 0, -4.65) → **(-5.00, 0, -4.55)**. `OpenRack` and `StockBox1`-`6` keep their locals and move with it. `FilingCabinet` local (6.60, 0, 0.1333) → **(6.60, 0, 0.0667)** and `CabinetPlant` (6.60, 1.12, 0.1333) → **(6.60, 1.12, 0.0667)**, so both stay at world (4.90, …, -4.45) | rack x -5.92 to -4.08, **z -4.90 to -4.20**, centred on z -4.55, the same z as the bay lamp beside it. The cartons stay inside the rack's box |
| `Props/DeliveryBay/FolderTray` | local (-0.85, 0, 0.06) → **(-0.85, 0, 0.01)**; its drop spots move with it | (-0.85, 0, -4.65); **z -4.925 to -4.375**; folder spots at world z -4.52 |
| `Props/DeliveryBay/SupplyShelf` | local (0.85, 0, 0.06) → **(0.85, 0, 0.01)**; rows and drop spots move with it | (0.85, 0, -4.65); **z -4.925 to -4.375**; `ReamTray` (0.85, 1.04, -4.65), `PenBoxTray` (0.85, 0.58, -4.65), `StapleBoxTray` (0.85, 0.12, -4.65) |
| `ReamToken`, `ReamToken2`, `ReamToken3` | local z 0.20 → **0.15** | (0.835 / 0.865 / 0.835, 1.04 / 1.11 / 1.18, **-4.51**) |
| `Props/DeliveryBay/ShelfCarton` | local (-1.25, 0.12, 0.08) → **(-1.25, 0.12, 0.03)** | (-1.25, 0.12, -4.63); z -4.82 to -4.44, still inside the folder unit's box |

The units' backs (-4.925) stay in front of the wainscot (-5.05) and the wall rail (-5.03); the nearest pilaster feet (x ±2.85) are 1.2 m to the side. Nothing else in `DeliveryBay` moves, and no stand spot moves.

| Check | Before | After |
| --- | --- | --- |
| Unloading aisle (unit fronts to the trolley's back, -3.7215) | 0.60 | **0.654** |
| BAY_STAND (0.25, -3.95) to the supply rows | 0.375 | **0.425** (reach 0.5); pens 0.29, staples 0.34 and the 0.23 body clearance to the trolley unchanged |
| C4_BOX_STAND (-0.35, -3.95) to the folder unit | 0.375 | **0.425**; box folder 0.45, found folder 0.40 unchanged |
| C1_STAND (1.80, -4.10) to the supply unit's corner | 0.257 | **0.302**; delivered reams 0.449 unchanged |
| C4_LEFTOVER_STAND (-1.80, -4.10) to the folder unit's corner | 0.257 | **0.302**; stand folders 0.345 unchanged |
| Reserve rack to the workbench's north end (-1.965) | 2.335 | 2.235 |
| Camera: the floor board | the steel covers the wall to about 1.66-1.70 | to about **1.72-1.76**: the ledge and the blank lower 0.3 m of the board; title and word (above 2.9) clear |
| Camera: banner and clock | the rack covers the wall to 2.07 | to **1.96**, further below the banner (2.30) |

Every container is 0.05 m further from its stand and still inside reach, so the facing scans are expected to hold. **Re-run the props test after the build.** If the trolley or C4 scan now loses a lot to its shelf, the first fix is to move the stands 0.025 m north, to (0.25, -3.975) and (-0.35, -3.975). The body stays 0.2535 m from the trolley, and the rows come back to 0.40. That changes two `STANDS` keys, `BAY_STAND`, `C4_BOX_STAND` and the integration test's stand spot.

### R8 and R10: darker steel, taller strips

The `environment-artist` has rebuilt `stock_shelving` (the brief above is updated):

- The frame and all decks use the new kit material **`paint_steel_warm` #7b7d74** (matte, about 0.48 albedo), replacing `paint_cool_grey` #aab4bf. The mid grey separates the units from the pale sage wall and reads as metal.
- The label strips are **0.80 × 0.06 m** (were 0.60 × 0.04), so each row's colour code reads at the overview.
- Each deck's front lip now hangs 0.08 below the deck top (was 0.06), so the clear height from a deck top to the lip above is 0.38 m (was 0.40). Deck tops and anchors are unchanged.

**Fit under the 0.38 m gap:**

| Pile | Top | Lip above | Clear |
| --- | --- | --- | --- |
| Staples (deck 1, one layer of 0.12) | 0.24 | 0.50 | 0.26 |
| Pens (deck 2, one layer of 0.06) | 0.64 | 0.96 | 0.32 |
| Reams (deck 3, five of 0.07) | 1.39 | 1.42 | 0.03 |
| Folders (folder unit deck 3, four of 0.038) | about 1.21 | 1.42 | 0.21 |

All four fit. The reams are tight but clear: the camera ray from the top ream's front edge passes under the lip at about 1.41, so every ream's front face stays visible. No scene change is needed: the strip is still surface 2 of each deck mesh, so the floor's strip overrides are unchanged. The workbench's steel (`paint_cool_grey` in its brief) now differs from the shelving; see "Decisions".

### Props test changes (fix round 1)

- **`COUNTS`:** `side_table.tscn` 4 → 5; `table_plant.tscn` 5 → 6.
- **`POSITIONS`:**
  - add `Props/FormsDesk/SideTable` (6.10, 0, -1.15) and `Props/FormsDesk/SidePlant` (6.10, 0.60, -1.15)
  - `Props/BackStock/OpenRack` (-5.0, 0, -4.65) → (-5.0, 0, -4.55); `BackStock/FilingCabinet` stays (4.9, 0, -4.45)
  - `Props/DeliveryBay/FolderTray` (-0.85, 0, -4.60) → (-0.85, 0, -4.65)
  - `Props/DeliveryBay/SupplyShelf` (0.85, 0, -4.60) → (0.85, 0, -4.65); `ReamTray` (0.85, 1.04, -4.65); `PenBoxTray` (0.85, 0.58, -4.65); `StapleBoxTray` (0.85, 0.12, -4.65)
  - `ReamToken` (0.835, 1.04, -4.51); `ReamToken3` (0.835, 1.18, -4.51)
  - `Props/DeliveryBay/ShelfCarton` (-1.25, 0.12, -4.63)
- **`_check_finishes`:** add `Props/FormsDesk/SideTable/Model/side_table_body` surface 0 = `wood_warm`, and `Props/FormsDesk/SideTable` to the no-sage list. The spec lists no steel-colour check for the shelving (only the folder deck's `kraft_dark` strip on surface 2, unchanged), so nothing names `paint_cool_grey` there. If the test was given a check on the native steel, it should now expect `paint_steel_warm` #7b7d74. `paint_steel_warm` contains no "sage", so the no-sage checks on `SHELF` and `FolderTray` still pass.
- **`_check_shelf`, "fits under the row above":** optionally raise its margin from 0.06 to 0.08 to match the new lip. It still passes: a pen tops out at 0.64 against 0.96, and a staple box at 0.24 against 0.50.
- **Unchanged:** `STANDS` and the four stand constants, `SPOT_SPANS` (only z moves), `FACINGS`, `_check_boxes_off` (the rack's cartons and the shelf carton stay inside their boxes), the obstacle check, and `test_run_check_floors.gd` (its stand spot (0.25, 0, -3.95) does not move).

## Revision 8 fix round 2 (for the set-dresser): placement from the player camera

**The user (2027-01-01), looking at the built floor from the in-game player camera** (lower and closer than the PreviewCamera, from the front left): "it looks off, fix how it's placed." Placement only: no new models, no challenge changes. **Approved by the user** (asked for directly).

**How it was checked.** Every change was applied in memory to the built scene (`r8f2_apply.gd`, scratch folder) and rendered from the PreviewCamera, top-down, and from a player-like camera at (-1.6, 5.6, 3.6) looking at (-3.4, 0.6, -2.0), fov 55. That camera reproduces the user's screenshot: `f2_built_player.png` is the build, `f2b_mock_player.png` the fix. A scratch copy of the props test (the new stand keys and constants, `storage_bin.tscn` 0 → 4, the mock applied after load, positions skipped) **passes**: collisions, stand spots, obstacle, C1 reams, the 12-state trolley scan and the 48-state C4 scan.

### What read wrong, and the fix

| Problem (player camera) | Fix |
| --- | --- |
| The trolley was parked right behind the counter clerk. Its brass handle ran through her head, and shelves, trolley, clerk and counter were all stacked on x 0 | The trolley parks parallel in front of the **supply unit** (centre x 1.20), turned so its **handle is at the east end**, away from her. The pens and staples stay on its north edge in front of their rows. The **folder delivery box is set down on the floor in front of the folder unit**, and the found folder lies behind the trolley's west end. The clerk's back is clear: from the player camera only the low deck's west end shows beside her, with nothing tall behind her head |
| The workbench floated mid-floor | It moves **0.25 m west, up against the pallet** (gap 0.1275 m). The pallet, its cartons and the bench now read as one unpacking station along the west wall. It keeps its turn: the render confirms the pegboard's tool face points east into the room and toward both cameras, with the bench's back rail on the pallet side. The short aisle stays shut (0.1275 < 0.44) and the bench still covers the pallet's whole length |
| The receiving desk with a plant table in front of it read as random | It moves onto the workbench's axis (**x -4.70**), so the bench and desk form one column down the arrival side with the lift exit corridor between them. Its east end is now 0.66 m from the left front plant table (was 0.41), so the two no longer read as a cluster. The plant table stays: it pairs with the right one around RUN |
| The steel units looked pale, thin and empty beside the full wooden rack, and the stands sat loose | The stands move in to **x ±2.00**, so their outer edges (±2.208) line up with the board's edges (±2.21) and the stock wall reads as one framed piece under the board. **Four `storage_bin`s** go on the two units' empty deck 4, so both units look stocked. The top deck stays empty so the board is not covered further. (The darker steel and taller strips of fix round 1 add weight.) The board still loses only its ledge and blank lower strip behind the steel |

### Exact positions

`DeliveryBay` origin stays (0, 0, -4.66), unscaled; locals below. Everything not listed keeps its fix round 1 transform.

| Node | Change (local) | World centre and footprint | Collision |
| --- | --- | --- | --- |
| `FolderStand` | (-2.05, 0, 0) → **(-2.00, 0, 0)** | x -2.208 to -1.792, z -4.868 to -4.452; 0.117 from the folder unit | yes |
| `FolderToken`, `FolderToken2` | → **(-2.00, 0.42 / 0.458, 0.113)** | (-2.00, …, -4.547) | no |
| `ReamStand` | (2.05, 0, 0) → **(2.00, 0, 0)** | x 1.792 to 2.208; 0.117 from the supply unit | yes |
| `ReamToken4`, `ReamToken5` | → **(2.00, 0.47 / 0.40, 0.08)** | (2.00, …, -4.58) | no |
| `Trolley` | **`Transform3D(0, 0, -1.5, 0, 1.5, 0, 1.5, 0, 0, 1.2, 0, 1.36)`** (turned -90°: local +Z to world -X, handle east) | (1.20, 0, -3.30); collision x 0.48 to 1.98, z -3.7215 to -2.8785; deck x 0.54 to 1.86, z -3.66 to -2.94; 0.654 m off the supply unit's front | yes |
| `PenBoxToken`, `PenBoxToken2` | → **(1.05, 0.31 / 0.37, 1.05)** | (1.05, …, -3.61); x 0.90 to 1.20 | no |
| `StapleBoxToken`-`3` | → **(1.35, 0.31 / 0.43 / 0.55, 1.06)** | (1.35, …, -3.60); x 1.28 to 1.42 | no |
| `FolderBox` | **`Transform3D(0.9, 0, 0, 0, 0.9, 0, 0, 0, 0.9, -0.45, 0, 0.58)`** (unturned, on the floor; body still off) | (-0.45, 0, -4.08); x -0.767 to -0.133, z -4.362 to -3.798 (0.013 off the folder unit's front), top 0.30 | no |
| `FolderToken3`, `4`, `5` | → **(-0.45, 0.11 / 0.072 / 0.034, 0.69)**, rotation as built (flat) | (-0.45, …, -3.97); footprint x -0.60 to -0.30, z -4.19 to -3.96, inside the box | no |
| `FolderToken6` | → **(0.50, 0.03, 0.91)**, rotation as built | (0.50, 0.03, -3.75); footprint about x 0.32 to 0.65, z -3.99 to -3.72: behind the trolley's west end | no |
| `StockBin1`-`4` (**new**) | `storage_bin.tscn` (kraft parts bin, no collider), unturned, at **(-1.25, 1.50, 0.10)**, **(-0.45, 1.50, 0.10)**, **(0.45, 1.50, 0.10)**, **(1.25, 1.50, 0.10)** | on deck 4 of each unit, two per unit at ±0.40 from the unit's centre, fronts 0.02 behind the lip; top 1.728, 0.05 under deck 5's lip (1.78) | none |
| `Props/IntakeTable` | origin (-4.45, 0, -0.75) → **(-4.70, 0, -0.75)**; children unchanged (`WorkTable` keeps its +90° turn, `Carton` stays at local (0, 0.62, 0.20)) | bench x -5.315 to -4.085, z -1.965 to 0.465; carton (-4.70, 0.93, -0.45) | yes (unchanged box) |
| `Props/Receiving` | origin (-4.45, 0, 2.1) → **(-4.70, 0, 2.1)**; children unchanged | desk x -5.43 to -3.97, z 1.69 to 2.43; laptop (-4.70, 0.62, 2.24); docket (-5.20, 0.62, 2.26) | yes |

### Stand spots

| Step | Old | New | Reach (what it must reach) | Body clearance |
| --- | --- | --- | --- | --- |
| C3 unloading (`BAY_STAND`) | (0.25, -3.95) | **(1.10, -3.95)** | supply rows 0.425; pens 0.29; staples 0.34 (the same offsets as before: pens (-0.05, +0.34), staples (+0.25, +0.35)) | trolley 0.2285; supply unit 0.425 |
| C4 box and found (`C4_BOX_STAND`) | (-0.35, -3.95) | **(0.10, -3.95)** | folder unit 0.443; the box's top folder 0.40; found folder 0.22 | supply unit 0.425; trolley 0.38; 0.233 from the floor box's edge (its body is off) |
| C1 (`C1_STAND`) | (1.80, -4.10) | unchanged | supply unit's corner 0.302; delivered reams 0.36 | ream stand 0.352; trolley 0.38 |
| C4 leftovers (`C4_LEFTOVER_STAND`) | (-1.80, -4.10) | unchanged | folder unit's corner 0.302; stand folders 0.334 | folder stand 0.352 |
| C2, C3 count | (3.75 / 5.25 / 0.45, -0.45) | unchanged | unchanged | unchanged |

### Checks

| Check | Result |
| --- | --- |
| Obstacle | pallet east x -5.4425 to bench west x -5.315: **0.1275 m** (< 0.44); the bench covers z -1.965 to 0.465, past the pallet's -1.5075 to 0.0075; the pallet's west gap (0.19) is unchanged |
| Alternate aisle | bench east x -4.085 to the counter's west end x -2.40: **1.685 m** (was 1.435) |
| Lift exit corridor | bench south end z 0.465 to the receiving desk z 1.69: 1.225 m. The desk's west end (-5.43) stays 0.02 m east of the lift landing box (x ≤ -5.45), so the landing is clear (the props test passes) |
| Back aisle behind the counter clerk | now open from the stock wall (z -4.375) to her chair (z -2.42) for x -2.4 to 0.48: nothing parked behind her |
| Trolley to the ream stand | the trolley's east end (1.98) passes in front of the ream stand (z -4.452) with 0.73 m between them; C1_STAND sits in that gap |
| Trolley to the counter | the trolley's front (z -2.8785) is 1.31 m behind the counter's back (z -1.57) and 0.46 m behind the chair's z line, but east of the chair (x ≥ 0.48 vs ≤ 0.285) |
| Folder box on the floor | in front of the folder unit's decks 1-2 at x -0.77 to -0.13. Those decks are empty there (the shelf carton is at x -1.49 to -1.01), so it hides no stock |
| PreviewCamera (`f2b_mock_cam.png`) | the stock wall reads framed under the board with its stands, bins on deck 4, the floor box at the folder unit and the trolley at the supply unit. The clerk sits against clear floor. The bench and pallet read as one station against the west wall |
| Player camera (`f2b_mock_player.png`) | the handle is at the far right end of the trolley, clear of the clerk's head; the pegboard tools face the camera; the receiving desk sits on the bench's line |
| R7 | zone 2 small decor: floor box, shelf carton, 4 bins (the bins are shelf stock: kraft parts bins, open-topped and 0.31 m wide, nothing like the small closed empty boxes that are counted) |
| Sage | unchanged at three (`storage_bin` has none) |

### Top-down plan after fix round 2

Generated by `plan_f2.gd` (scratch folder), with the same grid and legend as the main plan. The stands sit under `l` and `r`. The bins are on deck 4, under the top deck, so they do not show.

```text
#########################################################  z -5.13 (wall)
# ...RRRRRRR...   ....111111.333333.... ............ppp #  z -4.88
# ff RRRRRRR  .   . l 111111 33a333 r . .      BBB  ppp #  z -4.63
# ff RRRRRRR  .   .   111111 333333   . .      BBB  ppp #  z -4.38
#             .   .  +   bbb       +  . .      BBB      #  z -4.13
#             .   .      bbb+ k +     . .               #  z -3.88
wh            .   .           TTnsTT  . .              hw  z -3.63
wh            .   .           TTTTTT  . .              hw  z -3.38
wh            .   .           TTTTTT  . .              hw  z -3.13
wh            .  .............TTTTTT.....              hw  z -2.88
wh            .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -2.63
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -2.38
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -2.13
wh     PIIII  .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -1.88
wh     PmmmI  .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -1.63
# XXXXXPmmmI  .  .~DgDDDDDDDcDDDDDDDgD~.. KKKKcKKKK tt hw  z -1.38
# XXXXXPmmmI  .  .~DDDDDDDDMMMDDDDDDDD~.. KKKFFFKKK tt hw  z -1.13
# XXXXXPIIII  .  .~DDDDDDDjMMMeDDDDDDD~.. KoKFFFKuK tt hw  z -0.88
# XXXXXPCCCI  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.63
# XXXXXPCCCI  .  .~~~~~~~~~~~~+~~~~~~~~..  +     +     hw  z -0.38
# XXXXXPIIII  .  .~~~~~~~~~~~~~~~~~~~~~................hw  z -0.13
L      PIIII  .  .......................               hw  z +0.12
L      PIIII  .                                        hw  z +0.37
L  @          .                                        hw  z +0.62
L             .                                        hw  z +0.87
L             .                                        hw  z +1.12
L             .                                         #  z +1.37
L             .                                         #  z +1.62
#      OOOOOO .ttt         QQQ         ttt              #  z +1.87
#      OOcOOO .ttt         QQQ         ttt              #  z +2.12
#      jOOOOO .ttt         QQQ         ttt             hw  z +2.37
wh            .                                        hw  z +2.62
whfff         .                                     fffhw  z +2.87
whfff         .                                     fffhw  z +3.12
wh            .                                        hw  z +3.37
# ppp         .                                     ppp #  z +3.62
# ppp         .                                     ppp #  z +3.87
# ppp         .                                     ppp #  z +4.12
# .............                                         #  z +4.37
=========================================================  open front edge, z 4.45
```

`b` is now the folder box on the floor; `k` the found folder behind the trolley's west end; `T` the trolley (handle at the east end) with `n` pens and `s` staples; `tt` (right) the forms plant table from fix round 1.

### Props test changes (`test_floor_04_props.gd`, fix round 2)

- **`COUNTS`:** `storage_bin.tscn` 0 → 4.
- **`POSITIONS`:**
  - `Props/IntakeTable/WorkTable` (-4.70, 0, -0.75); `Props/IntakeTable/Carton` (-4.70, 0.93, -0.45)
  - `Props/Receiving/Desk` (-4.70, 0, 2.1); `ReceivingLaptop` (-4.70, 0.62, 2.24); `Docket` (-5.20, 0.62, 2.26)
  - `DeliveryBay/FolderStand` (-2.00, 0, -4.66); `FolderToken` (-2.00, 0.42, -4.547)
  - `DeliveryBay/ReamStand` (2.00, 0, -4.66); `ReamToken4` (2.00, 0.47, -4.58); `ReamToken5` (2.00, 0.40, -4.58)
  - `DeliveryBay/Trolley` (1.20, 0, -3.30)
  - `DeliveryBay/FolderBox` (-0.45, 0, -4.08); `FolderToken3` (-0.45, 0.11, -3.97); `FolderToken6` (0.50, 0.03, -3.75)
  - `PenBoxToken` (1.05, 0.31, -3.61); `PenBoxToken2` (1.05, 0.37, -3.61); `StapleBoxToken` (1.35, 0.31, -3.60); `StapleBoxToken3` (1.35, 0.55, -3.60)
  - optional: `DeliveryBay/StockBin1`-`4` at (∓1.25 / ∓0.45, 1.50, -4.56)
- **`FACINGS`:** `Props/DeliveryBay/Trolley` (1, 0, 0) → **(-1, 0, 0)**.
- **`STANDS`, keys only (paths unchanged):** (0.25, -3.95) → **(1.10, -3.95)**; (-0.35, -3.95) → **(0.10, -3.95)**.
- **Constants:** `BAY_STAND` (1.10, 0, -3.95); `C4_BOX_STAND` (0.10, 0, -3.95). `C1_STAND` and `C4_LEFTOVER_STAND` unchanged.
- **Unchanged:** the obstacle check (the gap becomes 0.1275), `_check_boxes_off`, `_check_supplies` (the folder box's body stays off), `SPOT_SPANS`, finishes, `INTERACTIVE`.

### Integration test changes (`test_run_check_floors.gd`, gameplay-engineer)

- `_test_floor_4_shelf_rows_follow_the_held_box` and `_test_floor_4_take_a_pen_box_back_off_the_shelf`: `var stand := Vector3(0.25, 0.0, -3.95)` → **`Vector3(1.10, 0.0, -3.95)`** in both. The spot is still in front of the supply unit (x 0.025 to 1.675), so its rows stay in reach. The second test faces the shelf's origin (0.85, -4.65) from the stand, which is still north of it.

## Revision 8 fix round 3 (for the set-dresser)

The room-critic scored the built fix round 2 from the PreviewCamera and both player cameras: R1-R8 4, **R9 3**, **R10 3**. The user's trolley and workbench problems are solved. This round fixes R9 and R10.

**How it was checked.** The changes were applied in memory to the built scene (`r8f3_apply.gd`, scratch folder) and rendered from the PreviewCamera (`f3_mock_cam.png`) and both player cameras (`f3_mock_left.png`, `f3_mock_right.png`, from the set-dresser's `player_view.gd`). A scratch copy of the props test, with the test changes below and the mock applied after load (positions skipped), **passes**: collisions, stand spots, obstacle, C1 reams, the trolley scan and the 48-state C4 scan with the new box stand.

### R10: the folder box off the clerk's head

From the front-right player view, the open `FolderBox` at (-0.45, 0, -4.08) sat right behind the counter clerk's head. Each player camera's sight line through her head meets the floor at about x ±0.5 behind her, so nothing low may stand between x -0.6 and 0.6 in front of the stock wall. **The box moves to (-1.20, 0, -4.05)**, in front of the folder unit's west half: in `f3_mock_right.png` it sits clear to the left of her head, and in `f3_mock_left.png` it sits in front of the folder unit, away from her.

The box is now 1.37 m from the found folder, which must stay behind the trolley's west end (x 0.32 or more). **One stand can no longer reach both, so C4 gets two stands**, one per lot, like C2's two:

| Stand | Position | Reaches | Body clearance |
| --- | --- | --- | --- |
| `C4_BOX_STAND` (**new position**) | **(-0.65, -3.95)** | folder unit 0.425; the box's top folder (x -1.35 to -1.05, z -4.16 to -3.93) 0.40 | box edge (x -0.883, body off) 0.233; folder unit 0.425; trolley 1.13; the clerk's chair 1.5 |
| `C4_FOUND_STAND` (**new constant**, the old box stand) | **(0.10, -3.95)** | folder unit 0.443; found folder 0.22 | supply unit 0.425; trolley 0.38 |
| `C4_LEFTOVER_STAND` | (-1.80, -4.10), unchanged | folder unit 0.302; stand folders 0.334 | box edge 0.283 |

From the box stand, the box lot lies west (-0.55, 0) and the folder unit north; the found folder is out of reach. From the found stand, the found folder lies east and the box is out of reach. Each lot's top wins a facing in all 48 states (mock PASS).

| Node | Change (local to `DeliveryBay`, origin (0, 0, -4.66)) | World centre and footprint |
| --- | --- | --- |
| `FolderBox` | (-0.45, 0, 0.58) → **(-1.20, 0, 0.61)**, basis `0.9` unturned as built, body off | (-1.20, 0, -4.05); x -1.517 to -0.883, z -4.332 to -3.768 (0.043 off the folder unit's front) |
| `FolderToken3`, `4`, `5` | → **(-1.20, 0.11 / 0.072 / 0.034, 0.72)**, rotation as built | (-1.20, …, -3.94); footprint x -1.35 to -1.05, z -4.16 to -3.93, inside the box |

### R9: stock on the decks that are not challenge rows

**The limit, said plainly:** of the ten decks on the stock wall, four are challenge containers that must start empty (the floor's "empty containers" principle). Those are the supply unit's decks 1-3 (staples, pens, paper, which holds only the 3 leftover reams) and the folder unit's deck 3 (folders). Both units' working heights (0.12 to 1.39) will always look part-empty at the start, and they fill as the player shelves. That is the challenge's "Running Low" story, not a dressing gap. Decor can only go on the other six decks. This round fills four of them and leaves gaps, so the wall reads as low stock, not as empty steel:

| Deck | Before | After |
| --- | --- | --- |
| Folder unit deck 1 (0.12) | one carton at x -1.25 | the carton moves to x -0.45, out from behind the floor box |
| Folder unit deck 2 (0.58) | empty | **one closed carton** at x -1.25 (above the floor box) |
| Folder unit deck 3 (1.04) | folder row (challenge) | unchanged, empty |
| Both units deck 4 (1.50) | two bins each | unchanged |
| Folder unit deck 5 (top, 1.86) | empty | **one closed carton** at the outer end, x -1.25 |
| Supply unit decks 1-3 | challenge rows | unchanged: empty but for the 3 leftover reams |
| Supply unit deck 5 (top, 1.86) | empty | **one closed carton** at the outer end, x 1.25 |

| Node | Scene | Local (in `DeliveryBay`) | World | Collision |
| --- | --- | --- | --- | --- |
| `ShelfCarton` (moved) | `cardboard_box.tscn`, body off (as built) | (-1.25, 0.12, 0.03) → **(-0.45, 0.12, 0.03)** | (-0.45, 0.12, -4.63); x -0.689 to -0.211, inside the folder unit's box | off |
| `ShelfCarton2` (**new**) | `cardboard_box.tscn`, closed, `Text` empty, `Body/Collision` disabled | **(-1.25, 0.58, 0.03)** | (-1.25, 0.58, -4.63); top 0.938, 0.022 under deck 3's lip (0.96) | off |
| `TopCarton1` (**new**) | as above | **(-1.25, 1.86, 0.03)** | (-1.25, 1.86, -4.63); top 2.22 | off |
| `TopCarton2` (**new**) | as above | **(1.25, 1.86, 0.03)** | (1.25, 1.86, -4.63); top 2.22 | off |

- **Why cartons, not bins or paper:** closed cartons are the reserve rack's stock, so the two storage pieces match. Paper stacks would read as reams, and small bins on the folder decks would crowd the challenge row. The bins stay on deck 4 only.
- **The top cartons and the board:** each carton covers the wall up to about 1.96 over its 0.48 m width at x ∓1.25. That is the board's blank lower corners, well under "ADDITION" (above 2.9). From the player cameras their tops just touch the board's lower edge. They sit at the outer ends only, so the board's centre stays clear.
- **Counts:** no counted prop changes. `cardboard_box.tscn` 11 → 14. The cartons are large, closed and taped, like the pallet's and the reserve rack's, and nothing like the small empty boxes that are counted.
- **R7:** zone 2 has the floor box plus the shelf stock (4 cartons, 4 bins). The shelf stock is the shelving's contents, as the reserve rack's six cartons are, so the zone's loose decor is the floor box alone.

### Optional: the filing cabinet on the back line

`BackStock/FilingCabinet` local (6.60, 0, 0.0667) → **(6.60, 0, 0.0333)** and `CabinetPlant` (6.60, 1.12, 0.0667) → **(6.60, 1.12, 0.0333)**: world (4.90, 0, **-4.50**), back z -4.9275, level with the stock wall's back line (-4.925). It keeps 1.65 m from the forms chair's back.

### Props test changes (`test_floor_04_props.gd`, fix round 3)

- **`COUNTS`:** `cardboard_box.tscn` 11 → 14.
- **`POSITIONS`:** `DeliveryBay/FolderBox` (-1.20, 0, -4.05); `FolderToken3` (-1.20, 0.11, -3.94); `DeliveryBay/ShelfCarton` (-0.45, 0.12, -4.63); add `ShelfCarton2` (-1.25, 0.58, -4.63), `TopCarton1` (-1.25, 1.86, -4.63), `TopCarton2` (1.25, 1.86, -4.63); `BackStock/FilingCabinet` (4.9, 0, -4.50).
- **`STANDS`:** key (0.10, -3.95) keeps its spot but now lists only `["DeliveryBay/FolderTray", "DeliveryBay/FolderToken6"]`. Add key **(-0.65, -3.95)**: `["DeliveryBay/FolderTray", "DeliveryBay/FolderToken3"]`.
- **Constants:** `C4_BOX_STAND` → **(-0.65, 0, -3.95)**; add **`C4_FOUND_STAND` := (0.10, 0, -3.95)**.
- **`_check_folder_facings`:** add `var at_found := _picked(runtime, C4_FOUND_STAND)` beside `at_stand`, and choose the stand per lot: `var seen: Dictionary = at_stand if lot_name == &"stand" else (at_found if lot_name == &"found" else at_box)`. This is exactly the edit that passed on the mock.
- **`_check_boxes_off`:** add `ShelfCarton2`, `TopCarton1` and `TopCarton2` to the disabled-collision check. Only the deck cartons (`ShelfCarton`, `ShelfCarton2`) sit inside the folder unit's collision box; the top cartons stand above it (top 2.22 vs 1.90), so check those two for "disabled" only.
- **Unchanged:** `BAY_STAND`, `C1_STAND`, `C4_LEFTOVER_STAND`, `SPOT_SPANS`, `FACINGS`, `INTERACTIVE`, finishes, the obstacle check.

### Integration test (`test_run_check_floors.gd`)

**No change.** Its floor 4 parts use the C3 stand (1.10, 0, -3.95) and node ids only; the folder steps place tokens by id, not from a stand.

## Revision 8 fix round 4 (for the set-dresser)

**The user (2027-01-01), approved:** "add a chair to the receiving desk and put the working table on the wall instead of the boxes … fix the spacing bcs it seems like there are more spaces on the right." This round builds on fix round 3, which is already in the scene and the props test.

**How it was checked.** The changes were applied in memory to the round-3 scene (`r8f4_apply.gd`, scratch folder) and rendered from the PreviewCamera, top-down and both player cameras (`f4c_mock_cam.png`, `f4c_mock_top.png`, `f4c_mock_left.png`, `f4c_mock_right.png`). A scratch copy of the current props test **passes** with the mock applied after load (positions skipped), `office_chair.tscn` 2 → 3, and the obstacle check made order-independent (below). It covers collisions, lift landing, stand spots, C1 reams, the trolley scan and the 48-state C4 scan.

### 1. The workbench on the west wall, the pallet in front of it

The user wants the bench where the pallet was, back to the wall. It keeps its +90° turn (the pegboard on local -Z points at the wall; the worktop and tool face point east into the room). Along the wall, the stretch between the window's heater cover (z ≤ -1.53) and the lift opening (z ≥ 0.1) is only 1.63 m, shorter than the bench's 2.43 m. So the bench stands with its back at x -6.565: clear of the heater covers (x -6.60) and of the pilaster foot at z -1.10 to -0.60 (x -6.72). Its north end runs 0.83 m in front of the window's lower part (pegboard top 1.40), and its south end stops at z 0.065, before the lift landing (z 0.1).

**The pallet (OBS-01) is parked in front of the bench** and keeps blocking the short way north from the lift. Bench and pallet now close the floor from the wall to x -4.09 over z -1.51 to 0.01. The wall-to-bench gap is 0.285 m and the bench-to-pallet gap 0.0275 m, both under the player's 0.44 m. The way round is still the alternate aisle east of the pallet. Story: the last drop's pallet was set down in front of the packing bench and is being unpacked onto it. The pallet goes on the receiving desk's axis (x -4.70), so the pallet and the desk line up down the arrival side.

| Node | Change | World | Collision |
| --- | --- | --- | --- |
| `Props/IntakeTable` | origin (-4.70, 0, -0.75) → **(-5.95, 0, -1.15)**, scale 1.5; children unchanged (`WorkTable` keeps `Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, 0, 0, 0)`; `Carton` stays at local (0, 0.62, 0.20) on the bench) | bench x -6.565 to -5.335, z -2.365 to 0.065, top 0.93, rail 1.40; carton (-5.95, 0.93, -0.85) | unchanged box |
| `Props/Obstacle` | origin (-6.05, 0, -0.75) → **(-4.70, 0, -0.75)**, scale 1.5; `Pallet` (turned 90°) and `Box1`-`3` keep their locals | pallet x -5.3075 to -4.0925, z -1.5075 to 0.0075; the cartons stay on it | unchanged |

| Check | Result |
| --- | --- |
| Short way north (wall to bench) | 0.285 m, closed |
| Bench to pallet | 0.0275 m, closed; the bench covers the pallet's whole length (z -2.365 to 0.065 around -1.5075 to 0.0075) |
| Alternate aisle | pallet east x -4.0925 to the counter's west end x -2.40: **1.69 m** |
| Lift landing (x ≤ -5.45, z 0.1 to 1.7) | clear: the bench ends at z 0.065 and the pallet starts at x -5.3075 |
| Lift exit corridor | pallet south end z 0.0075 to the receiving desk z 1.69: 1.68 m |
| Camera | the bench reads as a wall bench, worktop and tools facing the room (`f4c_mock_left.png`); the pallet's cartons stand in front of it, lower than the pegboard |

**Obstacle check (`_check_obstacle`) needs one change.** It assumed the pallet is west of the table. The node paths (`Props/Obstacle/Pallet/Body/Collision`, `Props/IntakeTable/WorkTable/Body/Collision`) still resolve. Replace the two gap lines with an order-independent version; this is the edit that passed on the mock:

```gdscript
var first := pallet if pallet.position.x < table_box.position.x else table_box
var second := table_box if first == pallet else pallet
var west_gap := first.position.x - ROOM_MIN.x
var east_gap := second.position.x - first.end.x
```

The "table covers the pallet's whole length" check and the three box-collision checks are unchanged.

### 2. A chair at the receiving desk

The desk (turned 180°) has its raised ledge toward the lift exit (north) and its work top, laptop and docket on the south side, with the screen facing south. The chair goes on the work-top side, turned 180° so the sitter faces the desk and, past it, the lift exit.

| Node | Scene | Transform (local to `Props/Receiving`, origin (-4.70, 0, 2.1), unscaled) | World | Collision |
| --- | --- | --- | --- | --- |
| `Props/Receiving/Chair` (**new**) | `office_chair.tscn`, Editable Children; seat `Model/office_chair_base/office_chair_seat` surface 2 (`cloth_teal`) → `cloth_cream_linen`, like the clerks' chairs | `Transform3D(-1.5, 0, 0, 0, 1.5, 0, 0, 0, -1.5, 0, 0, 0.85)` | (-4.70, 0, 2.95); collision about x -5.13 to -4.27, z 2.58 to 3.36; 0.15 m behind the desk | yes |

Clearances: the front-left lamp 0.84 m, the front-left planter 0.6 m, the left front plant table 0.96 m, the open front edge 1.09 m. The chair is south of the desk, off the lift exit corridor (z 0.1 to 1.69) and every route. No coworker is added (the user asked for a chair); the empty staffed chair reads as "the receiver stepped away", like the other stations' chairs.

### 3. Balance: moving weight from left to right

With the bench on the wall and the pallet in front, the left still holds the bench, pallet, receiving desk and chair. So the right takes the storage that belongs to it, without adding pieces:

| Node | Change | World | Why |
| --- | --- | --- | --- |
| `Props/BackStock` | origin (-5.00, 0, -4.55) → **(4.50, 0, -4.55)**; `OpenRack` and `StockBox1`-`6` keep their locals | rack x 3.58 to 5.42, z -4.90 to -4.20, behind the forms clerk on the forms axis (x 4.50), under the emblem's left half; 0.23 from the x 3.35 pilaster foot, 0.43 from the back-right planter; 1.78 behind the forms chair | the reserve stock moves from the dense left to the sparse right (its revision 7 spot) |
| `BackStock/FilingCabinet` | local → **(1.1333, 0, 1.5667)**, unturned (drawers +Z) | (6.20, 0, -2.20); x 5.825 to 6.575, z -2.625 to -1.775, on the right wall's pier between the windows (z -2.68 to -1.57), clear of the pilaster foot (x ≥ 6.72) | the cabinet leaves the back wall to the rack and returns beside the forms clerk |
| `BackStock/CabinetPlant` | local → **(1.1333, 1.12, 1.5667)** | (6.20, 1.68, -2.20) | on the cabinet |
| `Props/FormsDesk/SideTable` | local (1.6, 0, 0) → **(1.6, 0, 2.85)** | (6.10, 0, 1.70); x 5.788 to 6.412, z 1.388 to 2.012, on the right wall's front pier (between the windows at z 1.17 and 2.28); 0.65 m from the front-right lamp | it was crowding the desk end next to the cabinet; here it fills the empty front-right band |
| `Props/FormsDesk/SidePlant` | local → **(1.6, 0.6, 2.85)** | (6.10, 0.60, 1.70) | on the table |

**The result** (`f4c_mock_cam.png`):

| Band | Left | Right |
| --- | --- | --- |
| Back | lamp | reserve rack and the back-right planter |
| Middle | the bench on the wall with its pallet | the forms desk, clerk and cabinet |
| Front | the receiving desk and chair | the plant table on the pier |

The back-left floor is now open (banner, clock and lamp above it): it is the route from the alternate aisle to the stock wall. The sage stays at three: the bay lamp (left, unchanged), the counter panels, and the cabinet (right). The strip between the forms desk's east end and the right wall reopens to 0.90 m.

**Unchanged:** the stock wall, trolley, counter, forms desk, every container, supply, stand spot and drop spot. `BayLamp` stays at (-6.40, 0, -4.55).

### Top-down plan after fix round 4

Generated by `plan_f4.gd` (scratch folder), same grid and legend as the main plan. `y` is the receiving chair. `P` is the bench's pegboard against the west wall, and `X` the pallet in front of the bench. `B` is the cabinet on the right wall's pier; `tt` on the right wall is the forms plant table on the front pier.

```text
#########################################################  z -5.13 (wall)
#                 ....111111.333333.... ...RRRRRRR..ppp #  z -4.88
# ff              . l 111111 33a333 r . .  RRRRRRR  ppp #  z -4.63
# ff              .   111111 333333   . .  RRRRRRR  ppp #  z -4.38
#                 .  +bbb          +  . .               #  z -4.13
#                 .   bbb+  + k +     . .               #  z -3.88
wh                .           TTnsTT  . .              hw  z -3.63
wh                .           TTTTTT  . .              hw  z -3.38
wh                .           TTTTTT  . .              hw  z -3.13
wh               .............TTTTTT.....              hw  z -2.88
wh.............  .~~~~~~~~~~~~~~~~~~~~~..               #  z -2.63
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq    BBB #  z -2.38
whPmmmI       .  .~~~~~~~~~qqq~~~~~~~~~..    qqq    BBB #  z -2.13
whPmmmI       .  .~~~~~~~~~qqq~~~~~~~~~..    qqq    BBB #  z -1.88
whPmmmI       .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -1.63
# PIIIIXXXXX  .  .~DgDDDDDDDcDDDDDDDgD~.. KKKKcKKKK    hw  z -1.38
# PCCCIXXXXX  .  .~DDDDDDDDMMMDDDDDDDD~.. KKKFFFKKK    hw  z -1.13
# PCCCIXXXXX  .  .~DDDDDDDjMMMeDDDDDDD~.. KoKFFFKuK    hw  z -0.88
# PCCCIXXXXX  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.63
# PIIIIXXXXX  .  .~~~~~~~~~~~~+~~~~~~~~..  +     +     hw  z -0.38
# PIIIIXXXXX  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.13
L             .  ........................              hw  z +0.12
L             .                         .              hw  z +0.37
L  @          .                         .              hw  z +0.62
L             .                         .              hw  z +0.87
L             .                         .              hw  z +1.12
L             .                         .               #  z +1.37
L             .                         .           tt  #  z +1.62
#      OOOOOO .ttt         QQQ         ttt          tt  #  z +1.87
#      OOcOOO .ttt         QQQ         ttt              #  z +2.12
#      jOOOOO .ttt         QQQ         ttt.............hw  z +2.37
wh      yyy   .                                        hw  z +2.62
whfff   yyy   .                                     fffhw  z +2.87
whfff   yyy   .                                     fffhw  z +3.12
wh            .                                        hw  z +3.37
# ppp         .                                     ppp #  z +3.62
# ppp         .                                     ppp #  z +3.87
# ppp         .                                     ppp #  z +4.12
# .............                                         #  z +4.37
=========================================================  open front edge, z 4.45
```

### Props test changes (`test_floor_04_props.gd`, fix round 4)

- **`COUNTS`:** `office_chair.tscn` 2 → 3.
- **`POSITIONS`:**
  - `Props/IntakeTable/WorkTable` (-5.95, 0, -1.15); `Props/IntakeTable/Carton` (-5.95, 0.93, -0.85)
  - `Props/Obstacle/Pallet` (-4.70, 0, -0.75)
  - add `Props/Receiving/Chair` (-4.70, 0, 2.95)
  - `Props/BackStock/OpenRack` (4.50, 0, -4.55); `Props/BackStock/FilingCabinet` (6.20, 0, -2.20)
  - `Props/FormsDesk/SideTable` (6.10, 0, 1.70); `Props/FormsDesk/SidePlant` (6.10, 0.60, 1.70)
- **`FACINGS`:** add `Props/Receiving/Chair` (0, 0, -1). `WorkTable` (1, 0, 0), `Pallet` (1, 0, 0) and `FilingCabinet` (0, 0, 1) are unchanged.
- **`CHAIR_SEATS`:** add `"Props/Receiving/Chair/Model/office_chair_base/office_chair_seat"` (cream).
- **`_check_obstacle`:** the order-independent gap lines above.
- **Unchanged:** `STANDS` and every stand constant, `SPOT_SPANS`, `INTERACTIVE`, `_check_boxes_off` (the rack's cartons move with `BackStock` and stay inside the rack; the bench carton stays off), the finishes apart from the new seat.

### Integration test (`test_run_check_floors.gd`, fix round 4)

**No change.** Its floor 4 parts use the C3 stand (1.10, 0, -3.95) and object ids only; nothing there refers to the bench, pallet, receiving desk, rack or cabinet.

## Revision 8 fix round 5 (for the set-dresser)

The room-critic scored rounds 3 and 4 as built R5 3, R6 3, everything else 4:

- **R5:** the filing cabinet on the right pier (6.20, -2.20) left a 0.22 m diagonal pinch with the forms desk's east end.
- **R6:** with the reserve rack moved to the back right, the back left became a bare block of about 4 × 3 m.

Placement only; no new pieces.

**How it was checked.** The changes were applied in memory to the built round-4 scene (`r8f5_apply.gd`, scratch folder) and rendered as `f5_mock_cam.png`, `f5_mock_top.png`, `f5_mock_left.png` and `f5_mock_right.png`. A scratch copy of the current props test (positions skipped) **passes**, and the unmodified test passes on the built scene.

### 1. The filing cabinet to the back left, under the clock

| Node | Change (local to `Props/BackStock`, origin (4.50, 0, -4.55), scale 1.5) | World | Collision |
| --- | --- | --- | --- |
| `BackStock/FilingCabinet` | (1.1333, 0, 1.5667) → **(-6.3333, 0, 0.0333)**, unturned (drawers +Z, facing the room) | **(-5.00, 0, -4.50)**; x -5.375 to -4.625, z -4.9275 to -4.0725; back 0.12 m off the wainscot (z -5.05), on the stock wall's back line (-4.925) | yes (the scene's own) |
| `BackStock/CabinetPlant` | → **(-6.3333, 1.12, 0.0333)** | (-5.00, 1.68, -4.50), top about 2.26 | no |

**Kept under `BackStock`**, so the test paths (`Props/BackStock/FilingCabinet` in `POSITIONS` and `FACINGS`) still resolve. The locals cross the room because `BackStock` is now the rack's group on the right. Reparenting to a new `Props/BackLeft` group would be tidier but would change two test paths. Do it only if the gameplay engineer updates those paths in the same commit.

| Check | Result |
| --- | --- |
| Clock and banner | centred under the clock (x -5.00) and the banner's centre (x -5.00). The cabinet and plant cover the wall only up to about 1.80, below the banner (2.30) and clock (2.94) |
| Back pilaster feet | x -5.375 to -4.625 is clear of the feet at x ≤ -6.50 and x ≥ -3.35 |
| Bench | the bench's north end (z -2.365) is 1.71 m from the cabinet's front (-4.0725), so the back-left floor stays a route |
| Route to the stock wall | open: from the alternate aisle north into the back-left floor, then east past the folder stand (x -2.208) at 2.6 m from the cabinet |
| Floor box, C4 leftover stand (-1.80, -4.10) | the floor box (x ≥ -1.517) is 2.1 m and the stand spot 2.6 m east of the cabinet; no change to reach or facings |
| R6 | the back left is anchored again by the 1.66 m sage cabinet with its plant under the clock and banner. That balances the reserve rack on the right, with the stock wall between them, and the back wall again has three storage pieces left, centre and right |

### 2. The bay lamp to the right pier

With the cabinet gone, the right pier (z -2.68 to -1.57) would be bare, and both sage pieces (the lamp and the cabinet) would sit in the back left. **The bay lamp moves from the back-left corner to the right pier.** It fills the pier, frames the forms clerk, and puts the sage accent back on the right: cabinet (left), counter panels (centre), lamp (right).

| Node | Change (local to `Props/DeliveryBay`, origin (0, 0, -4.66)) | World | Collision |
| --- | --- | --- | --- |
| `DeliveryBay/BayLamp` | (-6.40, 0, 0.11) → **(6.30, 0, 2.46)**; native sage shade kept | **(6.30, 0, -2.20)**; x 6.015 to 6.585, z -2.485 to -1.915, on the pier (clear of the heater covers, which only run under the windows, and of the pilaster foot at x ≥ 6.72) | yes |

- **The pinch:** the lamp's nearest edge is 0.467 m from the forms desk's east corner (5.70, -1.57), against the cabinet's 0.22 m. The strip along the right wall stays passable.
- **The path:** `BayLamp` stays in `DeliveryBay` so the lamp-shade test path (`BAY_LAMP`) still resolves.
- **The old corner:** the back-left corner (x -6.7 to -6.1) is now open floor beside the cabinet.

### 3. Optional: the bench 0.15 m closer to the wall (not taken)

Moving `IntakeTable` to x -6.10 would put the bench's back at x -6.715. Along its north 0.83 m (z -2.365 to -1.53) that runs into the window's heater cover (x -6.85 to -6.60), and it would sit 0.005 m from the pilaster foot at z -1.10 to -0.60. The current back line (-6.565) is the closest clean one: 0.035 m in front of the heater cover face. **Keep the bench at (-5.95, 0, -1.15).** The gaps are unchanged: wall to bench 0.285, bench to pallet 0.0275.

### Top-down plan after fix round 5

Generated by `plan_f5.gd` (scratch folder), with the same grid and legend as before. `B` (back left) is the cabinet under the clock, and `ff` on the right wall is the bay lamp on the pier.

```text
#########################################################  z -5.13 (wall)
#      BBB        ....111111.333333.... ...RRRRRRR..ppp #  z -4.88
#      BBB        . l 111111 33a333 r . .  RRRRRRR  ppp #  z -4.63
#      BBB        .   111111 333333   . .  RRRRRRR  ppp #  z -4.38
#      BBB        .  +bbb          +  . .               #  z -4.13
#                 .   bbb+  + k +     . .               #  z -3.88
wh                .           TTnsTT  . .              hw  z -3.63
wh                .           TTTTTT  . .              hw  z -3.38
wh                .           TTTTTT  . .              hw  z -3.13
wh               .............TTTTTT.....              hw  z -2.88
wh.............  .~~~~~~~~~~~~~~~~~~~~~..               #  z -2.63
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq     ff #  z -2.38
whPmmmI       .  .~~~~~~~~~qqq~~~~~~~~~..    qqq     ff #  z -2.13
whPmmmI       .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -1.88
whPmmmI       .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -1.63
# PIIIIXXXXX  .  .~DgDDDDDDDcDDDDDDDgD~.. KKKKcKKKK    hw  z -1.38
# PCCCIXXXXX  .  .~DDDDDDDDMMMDDDDDDDD~.. KKKFFFKKK    hw  z -1.13
# PCCCIXXXXX  .  .~DDDDDDDjMMMeDDDDDDD~.. KoKFFFKuK    hw  z -0.88
# PCCCIXXXXX  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.63
# PIIIIXXXXX  .  .~~~~~~~~~~~~+~~~~~~~~..  +     +     hw  z -0.38
# PIIIIXXXXX  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.13
L             .  ........................              hw  z +0.12
L             .                         .              hw  z +0.37
L  @          .                         .              hw  z +0.62
L             .                         .              hw  z +0.87
L             .                         .              hw  z +1.12
L             .                         .               #  z +1.37
L             .                         .           tt  #  z +1.62
#      OOOOOO .ttt         QQQ         ttt          tt  #  z +1.87
#      OOcOOO .ttt         QQQ         ttt              #  z +2.12
#      jOOOOO .ttt         QQQ         ttt.............hw  z +2.37
wh      yyy   .                                        hw  z +2.62
whfff   yyy   .                                     fffhw  z +2.87
whfff   yyy   .                                     fffhw  z +3.12
wh            .                                        hw  z +3.37
# ppp         .                                     ppp #  z +3.62
# ppp         .                                     ppp #  z +3.87
# ppp         .                                     ppp #  z +4.12
# .............                                         #  z +4.37
=========================================================  open front edge, z 4.45
```

### Props test changes (`test_floor_04_props.gd`, fix round 5)

- **`POSITIONS`:** `Props/BackStock/FilingCabinet` (6.20, 0, -2.20) → **(-5.00, 0, -4.50)**; `Props/DeliveryBay/BayLamp` (-6.4, 0, -4.55) → **(6.30, 0, -2.20)**.
- **Unchanged:** `COUNTS`, `FACINGS` (the cabinet still faces (0, 0, 1)), `BAY_LAMP` and the native-sage check, `STANDS`, every constant, `_check_obstacle`, `_check_boxes_off`.

### Integration test (`test_run_check_floors.gd`, fix round 5)

**No change.**

## Revision 9: a recognisable holder for each variable (approved and built 2027-01-01)

**The problem (the user, 2027-01-01):** on the two big steel units the reams, pens, staples and folders sit on look-alike grey decks. The player cannot tell at a glance which deck is which. **The approved direction** is the challenge-designer's combined proposal: each variable gets its own holder, with its own shape and colour. The holders stand side by side at a height that reads over the counter from the low player camera. The steel shelving becomes back-wall stock decor. **The user approved this section, and it is built** (2027-01-01); the briefs below match the models as built. "Revision 9 fix round 1" re-spaces the row.

**Kept:**

- every node path the scripts use: `Props/DeliveryBay/SupplyShelf/ReamTray`, `PenBoxTray` and `StapleBoxTray` (with their metadata, still set inside `supply_shelf.tscn`), and `Props/DeliveryBay/FolderTray`;
- every object id, variable key, tray kind and supply count, and the 30 `interactive_objects`;
- the C1 leftover reams through `start_tray`;
- the obstacle, the trolley and its position;
- C1-C4 play: C1 3 then 5; C2 4 then 7; C3 2, 3, then 5; C4 2, 5, then 6.

**No script change is needed.**

**How it was checked.** The layout was applied in memory to the built round-5 scene with coloured stand-in boxes for the four holders, each with its own collider (`r9_apply.gd`). It was rendered as `r9_mock_cam.png`, `r9_mock_top.png`, `r9_mock_left.png` and `r9_mock_right.png` (from `player_view.gd`). A scratch copy of the props test with the new `STANDS`, constants and counts passed the collision, stand-spot, C1 ream, trolley and 48-state C4 checks; positions, spans and `_check_shelf` were skipped because the stand-ins are not the final models. The only failures were the three decor-carton checks that this section rewrites (the old "inside the folder unit" rule and the removed `TopCarton2`).

### The layout: one row of four holders

Every holder's front sits on one line at **z -4.35**, 0.63 m off the trolley's back, which keeps the unloading aisle. Each holder stands free, its back between z -4.67 and -4.85. West to east along the back wall:

| Piece | Node (unchanged path) | World centre | Footprint (x; z) | Item tops | Why here |
| --- | --- | --- | --- | --- | --- |
| folder stand | `FolderStand` (unchanged) | (-2.00, 0, -4.66) | -2.208 to -1.792; -4.868 to -4.452 | 0.46 | C4 leftovers |
| **folder rack** | `FolderTray` → instance of **`folder_rack.tscn`** | (-1.20, 0, -4.61) | -1.575 to -0.825; -4.84 to -4.48 (as built: the model sits behind its origin, z -0.231 to 0.128) | 0.85 to 0.98 | beside its stand; the floor box (-1.20, -4.05) sits in front of it, 0.15 clear |
| *(open floor behind the clerk)* | - | x -0.825 to 0.31 | - | - | kept empty on purpose: both player cameras look through the clerk's head onto this strip (fix round 3) |
| **staple bins** | `SupplyShelf/StapleBoxTray`, whose `Row` is **`staple_bin_rack.tscn`** | (0.70, 0, -4.51) | 0.31 to 1.09; -4.67 to -4.35 | 0.95 | C3 row, behind the trolley's west half |
| **pen tray** | `SupplyShelf/PenBoxTray`, whose `Row` is **`pen_display_tray.tscn`** | (1.45, 0, -4.55) | 1.22 to 1.68; -4.725 to -4.357 (as built, z -0.175 to 0.193) | about 0.99 (rim to 1.00) | C3 row, behind the trolley's centre |
| **paper cart** | `SupplyShelf/ReamTray`, whose `Row` is **`paper_cart.tscn`** | (2.10, 0, -4.60) | 1.791 to 2.368 (as built, x -0.309 to 0.268, handle on -X); collision 1.77 to 2.39; -4.85 to -4.35 | 1.30 with 5 reams | C1, next to the ream stand |
| ream stand | `ReamStand` | **(2.75, 0, -4.66)** (was 2.00) | 2.542 to 2.958; -4.868 to -4.452 | 0.58 | the delivered reams beside the cart. Clear of the pilaster foot behind it (x 2.85 to 3.35, z ≤ -4.92) and 0.62 from the reserve rack |
| steel unit (decor) | **new `DeliveryBay/StockShelving`** (`stock_shelving.tscn`) | (-3.60, 0, -4.625) | -4.425 to -2.775; -4.90 to -4.35 | - | back-wall stock: 0.20 m from the cabinet, 0.57 m from the folder stand, in front of the x -3.35 pilaster foot (back -4.90 vs foot face -4.92). Its strips stay the native blank `paper_warm` |

**`SupplyShelf` becomes a plain grouping node.** `supply_shelf.tscn` is rebuilt: the root `SupplyShelf` (`Node3D`, no model, no collider) keeps the three tray nodes and their metadata. It sits at `DeliveryBay` local **(1.40, 0, 0.31)**, world (1.40, 0, -4.35). The trays sit at holder base height:

| Tray (local to `SupplyShelf`) | World | `Row` | `DropSpot`s (local to the tray) |
| --- | --- | --- | --- |
| `StapleBoxTray` **(-0.70, 0, -0.16)** | (0.70, 0, -4.51) | `staple_bin_rack.tscn` at (0, 0, 0) | 1-3 at (-0.26 / 0 / 0.26, 0.78, 0), one box per bin |
| `PenBoxTray` **(0.05, 0, -0.20)** | (1.45, 0, -4.55) | `pen_display_tray.tscn` at (0, 0, 0) | 1 at (0, 0.88, 0.08), 2 at (0, 0.93, -0.06); both copy the tray's slot anchors, tilted +20° about X (front down) |
| `ReamTray` **(0.70, 0, -0.25)** | (2.10, 0, -4.60) | `paper_cart.tscn` at (0, 0, 0) | 1-5 at (∓0.015 alternating, 0.85 + 0.09 (n - 1), 0.07) |

`FolderTray` (`folder_rack.tscn`) sits at `DeliveryBay` local **(-1.20, 0, 0.05)**. Its `DropSpot1`-`7` stay children in the floor scene: origins (∓0.17, 0.85 + 0.0357 ⌊(n-1)/2⌋, 0.013 ⌊(n-1)/2⌋), two columns, basis = the flat folder basis at 0.85 rotated +20° about X (front down), copying the rack's column anchors.

**Tokens** (locals in `DeliveryBay`; the code re-seats the leftover reams on `DropSpot1`-`3` at bind):

| Token | Local | World |
| --- | --- | --- |
| `ReamToken`, `2`, `3` (leftover) | (2.085 / 2.115 / 2.085, 0.85 / 0.94 / 1.03, 0.13) | on the cart, z -4.53 |
| `ReamToken4`, `5` (delivered) | (2.75, 0.49 / 0.40, 0.08) | on the ream stand |
| `PenBoxToken`, `2` | **(1.30, 0.31 / 0.38, 1.05)** | on the trolley's north edge, east of centre (x 1.12 to 1.48) |
| `StapleBoxToken`-`3` | **(0.90, 0.31 / 0.48 / 0.65, 1.06)** | on the trolley's north edge, west (x 0.80 to 1.00) |
| folders | unchanged (stand, floor box, found folder) | - |

The staples lot (west) and the pens lot (east) sit in front of their holders' order (staples west, pens east), 0.20 m either side of the C3 stand's line.

**Steel unit decor** (reduced, with gaps, so it reads "running low"):

- `ShelfCarton` (-3.95, 0.12, 0.06)
- `ShelfCarton2` (-3.25, 0.58, 0.06)
- `TopCarton1` (-3.95, 1.86, 0.06)
- `StockBin1` (-4.00, 1.50, 0.10)
- `StockBin2` (-3.20, 1.50, 0.10)

All are in `DeliveryBay` locals with their bodies off. **Delete** `TopCarton2`, `StockBin3` and `StockBin4`.

**The old units:** `FolderTray`'s `stock_shelving` instance is replaced by the folder rack. `SupplyShelf` loses its steel model and collider.

### Stand spots (Revision 9)

| Step | Stand | Reaches | Body clearance |
| --- | --- | --- | --- |
| C1 | **`C1_STAND` (2.50, -4.05)** (was 1.80, -4.10) | paper cart 0.31; delivered reams 0.42 (offset (+0.25, -0.51), as before) | cart 0.30; ream stand 0.40; trolley 0.52 |
| C3 unloading | `BAY_STAND` (1.10, -3.95), unchanged | staple bins 0.40; pen tray 0.41; staples on the trolley 0.32; pens 0.30 | trolley 0.23; holders 0.40 |
| C4 leftovers | `C4_LEFTOVER_STAND` (-1.80, -4.10), unchanged | folder rack 0.375; stand folders 0.334 | rack 0.375; stand 0.352 |
| C4 box | **`C4_BOX_STAND` (-0.75, -4.05)** (was -0.65, -3.95; moved from the first draft's -0.70, -4.00, which reached the as-built rack at 0.498, right at the 0.5 limit) | folder rack 0.44 (front face z -4.482); the box's top folder 0.30 | rack collision 0.43; floor box edge (body off) 0.13 |
| C4 found | `C4_FOUND_STAND` (0.10, -3.95), unchanged | found folder 0.22. The folder rack is 0.93 away: the player carries the found folder to the rack and confirms at the box stand, as on C2's two stands | trolley 0.38 |

The C3 stand no longer needs to reach the paper cart. The paper row is C1's, confirmed at the C1 stand.

### Sight lines

- **Player cameras:** from the low cameras (about y 5.6, z 3.6) a holder item at height 1.0 and z -4.6 clears the counter's back edge (0.91) by 1.8 m and the clerk's head (1.3) by 1.2 m. Every item top is 0.85 to 1.30, so every holder reads over the counter. The mocks confirm it: four colour blocks in a row, with the clerk's head in the open gap.
- **Trolley:** its load (top 0.67) and handle (1.41, east end, x 1.86 to 1.98) stay below the line to the pen tray and cart items.
- **The floor board:** nothing at the back wall under it is taller than 1.30 now. The board is fully clear, and the steel unit and cabinet sit outside its width.

### Colours and the accent

| Variable | Holder | Token |
| --- | --- | --- |
| paper_reams | cart front panel in the ream band colour | white (`paper_warm`) wrap with a band |
| pen_boxes | cobalt rim | cobalt box, tinted lid showing pen caps |
| staple_boxes | mustard bins | mustard box, raised staple graphic |
| manila_folders | wood cradle, steel pedestal | floor 4's folders get a manila override |

- **Ream band colour: plum, not red** (see "Open questions"). Plum is the kit's existing `bin_plum.tres` value, so it needs no new material.
- **Sage** stays at three (cabinet, counter panels, bay lamp). None of the new pieces uses sage.
- **The four codes stay apart** from the terracotta floor and the kraft cartons. Plum and cobalt differ in value, and mustard and manila differ in saturation.

### Model briefs (interactables-artist)

All four holders:

- are built at final size and placed at scale 1.0, origin at the base centre, front +Z;
- use the shared kit: `paint_steel_warm` steel, `rubber_dark`, `wood_warm`, `wood_ink_trim`, `ink_outline`, `brass`, plus each variable's colour;
- have a root `Node3D`, `Model` (the GLB) and `Body` (`StaticBody3D`) with one `Collision` box of the full footprint at half height;
- carry no text (no captions on this floor).

| Holder (files: `art_source/world/objects/<name>.blend`, `features/world/assets/objects/<name>.glb`, `features/world/scenes/objects/<name>.tscn`, add to `objects.txt`) | Size | Silhouette and parts | Colour code | Anchors (the drop spots copy them) | Collision |
| --- | --- | --- | --- | --- | --- |
| **`paper_cart`** | **as built:** 0.577 W (x -0.309 to 0.268, handle on -X) × 0.89 H × 0.50 D | a small steel stock trolley: four posts on rubber casters, an open lower shelf at 0.15, and at the top a shallow cradle (floor at 0.85 minus its 0.01 mat, side lips 0.04) sized for 0.42 × 0.31 reams with 0.05 to spare. A solid front panel below the cradle (y 0.18 to 0.78) carries the colour; a small push handle on the -X side, below 0.86 | front panel plum (`bin_plum`) | `paper_cart_stack_anchor` (0, 0.85, 0.07); stack pitch 0.09 (the rebuilt ream) | 0.62 × 0.89 × 0.50 at (-0.02, 0.445, 0) (covers the handle) |
| **`pen_display_tray`** | **as built:** 0.46 W × 1.00 H × 0.37 D (z -0.175 to 0.193) | a slim steel pedestal with a sloped display tray on top, tilted 20° toward the camera (front edge low); two recessed slots, front-lower and back-upper, each sized for one 0.36 × 0.14 pen box laid long side along X; a raised rim round the tray | cobalt rim (`paint_cobalt`) | `pen_display_tray_slot_1_anchor` (0, 0.88, 0.08), `_slot_2_anchor` (0, 0.93, -0.06), both rotated +20° about X (front down) | 0.46 × 1.00 × 0.37 at (0, 0.50, 0.01) |
| **`staple_bin_rack`** | 0.78 W × 0.95 H × 0.32 D | a low steel drawer cabinet: three closed drawers (y 0.05 to 0.72, brass pulls) and on top three open bins in a row (each 0.24 W × 0.26 D, floor at 0.78, back and sides to 0.95, front lip cut down to 0.84 so the box fronts show) | bins mustard (`paint_mustard`) | `staple_bin_rack_bin_1_anchor` … `_bin_3_anchor` at (-0.26 / 0 / 0.26, 0.78, 0) | 0.78 × 0.95 × 0.32 at (0, 0.475, 0) |
| **`folder_rack`** | **as built:** 0.75 W × 0.934 H × 0.36 D, sitting behind its origin (z -0.231 to 0.128) | a cascade cradle on a steel pedestal: a wood tray tilted 20° front-down, centre surface at y 0.83, with a front stop lip and a low divider between two columns of flat folders | cradle `wood_warm` with `wood_ink_trim` edges; pedestal steel (the manila is on the folders) | `folder_rack_column_1_anchor` (-0.17, 0.85, 0) and `_column_2_anchor` (0.17, 0.85, 0), rotated +20° about X (front down); layer pitch 0.0357 up and 0.013 forward (0.038 along the tilt) | 0.75 × 0.934 × 0.36 at (0, 0.467, -0.052) |

**Rebuilt tokens.** The sizes are baked in, so every drop spot is at scale 1.0. The tokens have no colliders (the supplies check). They are rebuilt in place and keep their scene names. `pen_box` and `staple_box` are used on floor 4 only. `paper_ream` is also placed on floor 5, which overrides its band to kraft, so the rebuilt ream must keep the band as its own material surface and floor 5's override must be re-checked after the rebuild:

| Token | Size | Look | Anchor |
| --- | --- | --- | --- |
| `paper_ream` | 0.42 × 0.09 × 0.31 | white `paper_warm` wrap with folded ends; a 0.08 plum band round the middle, visible on top and front | `paper_ream_top_anchor` (0, 0.09, 0) |
| `pen_box` | 0.36 × 0.07 × 0.14 | cobalt box; the lid has a `glass_pale` window over six pen caps (ink and brass) | `pen_box_top_anchor` (0, 0.07, 0) |
| `staple_box` | 0.20 × 0.17 × 0.17 | mustard box with a raised ink staple graphic on +Z and top | `staple_box_top_anchor` (0, 0.17, 0) |

**Folders:** the shared `file_folder` stays untouched (floors 1 and 3 use it). On floor 4's `FolderToken`-`6` only, set the Editable Children override of the `kraft_body` surface to a new floor sub-resource `manila` #e3c27a, so the tab and the kraft edge line stay.

### Top-down plan (Revision 9)

Generated by `plan_r9.gd` (scratch folder), with the same grid and legend as the main plan.

| Mark | Piece |
| --- | --- |
| `Y` | folder rack |
| `S` | staple bins |
| `N` | pen tray |
| `A` | paper cart |
| `r` | delivered reams on the ream stand (x 2.75) |
| `l` | leftover folders on the folder stand |
| `U` | the decor steel unit |
| `B` | the cabinet |
| `b` | the floor box |
| `s` `n` | the staples and pens lots on the trolley `T` |

```text
#########################################################  z -5.13 (wall)
#      BBB UUUUUU .........................RRRRRRR..ppp #  z -4.88
#      BBB UUUUUU . l YYY     SSSNN AA r.  RRRRRRR  ppp #  z -4.63
#      BBB UUUUUU .           SSSNN AA  .  RRRRRRR  ppp #  z -4.38
#      BBB        .  +bbb             + .               #  z -4.13
#                 .   bbb+  + k +       .               #  z -3.88
wh                .           TTsnTT    .              hw  z -3.63
wh                .           TTTTTT    .              hw  z -3.38
wh                .           TTTTTT    .              hw  z -3.13
wh               .............TTTTTT.....              hw  z -2.88
wh.............  .~~~~~~~~~~~~~~~~~~~~~..               #  z -2.63
wh            .  .~~~~~~~~~qqq~~~~~~~~~..    qqq     ff #  z -2.38
whPmmmI       .  .~~~~~~~~~qqq~~~~~~~~~..    qqq     ff #  z -2.13
whPmmmI       .  .~~~~~~~~~qqq~~~~~~~~~..    qqq        #  z -1.88
whPmmmI       .  .~~~~~~~~~~~~~~~~~~~~~..               #  z -1.63
# PIIIIXXXXX  .  .~DgDDDDDDDcDDDDDDDgD~.. KKKKcKKKK    hw  z -1.38
# PCCCIXXXXX  .  .~DDDDDDDDMMMDDDDDDDD~.. KKKFFFKKK    hw  z -1.13
# PCCCIXXXXX  .  .~DDDDDDDjMMMeDDDDDDD~.. KoKFFFKuK    hw  z -0.88
# PCCCIXXXXX  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.63
# PIIIIXXXXX  .  .~~~~~~~~~~~~+~~~~~~~~..  +     +     hw  z -0.38
# PIIIIXXXXX  .  .~~~~~~~~~~~~~~~~~~~~~..              hw  z -0.13
L             .  ........................              hw  z +0.12
L             .                         .              hw  z +0.37
L  @          .                         .              hw  z +0.62
L             .                         .              hw  z +0.87
L             .                         .              hw  z +1.12
L             .                         .               #  z +1.37
L             .                         .           tt  #  z +1.62
#      OOOOOO .ttt         QQQ         ttt          tt  #  z +1.87
#      OOcOOO .ttt         QQQ         ttt              #  z +2.12
#      jOOOOO .ttt         QQQ         ttt.............hw  z +2.37
wh      yyy   .                                        hw  z +2.62
whfff   yyy   .                                     fffhw  z +2.87
whfff   yyy   .                                     fffhw  z +3.12
wh            .                                        hw  z +3.37
# ppp         .                                     ppp #  z +3.62
# ppp         .                                     ppp #  z +3.87
# ppp         .                                     ppp #  z +4.12
# .............                                         #  z +4.37
=========================================================  open front edge, z 4.45
```

### Props test changes (`test_floor_04_props.gd`, Revision 9)

- **`COUNTS`:**
  - `stock_shelving.tscn` stays 1 (now the decor unit `DeliveryBay/StockShelving`)
  - add `folder_rack.tscn`, `paper_cart.tscn`, `pen_display_tray.tscn` and `staple_bin_rack.tscn`: 1 each
  - `supply_shelf.tscn` stays 1
  - `cardboard_box.tscn` 14 → 13; `storage_bin.tscn` 4 → 2
  - tokens unchanged (reams 5, pen boxes 2, staple boxes 3, folders 6)
- **`CONTAINERS`:** unchanged (keys, labels, spot counts 5 / 7 / 2 / 3 / 7 / 7).
- **`ROWS`:** the row check changes from a mesh name to the holder scene: `"ReamTray": ["paper_cart.tscn", "paper_ream.tscn"]`, `"PenBoxTray": ["pen_display_tray.tscn", "pen_box.tscn"]`, `"StapleBoxTray": ["staple_bin_rack.tscn", "staple_box.tscn"]`.
- **`_check_shelf`, rewritten:**
  - `SupplyShelf` has no `Model` and no collider.
  - Each tray's `Row` is an instance of its holder scene, with exactly one `Body/Collision`.
  - The rows' metadata stays in `supply_shelf.tscn` (keep that check).
  - Drop `SHELF_FRAME`, `LIP_DROP`, the "fits under the row above" loop and the label-strip checks: nothing stacks any more.
- **`SPOT_SPANS`:** `ReamTray` [0.85, 1.21, 1.0]; `PenBoxTray` [0.88, 0.93, 1.0]; `StapleBoxTray` [0.78, 0.78, 1.0]; `FolderTray` [0.85, 0.957, 0.85]; `BoxTray` unchanged.
- **`POSITIONS`:**
  - `SupplyShelf` (1.40, 0, -4.35); `StapleBoxTray` (0.70, 0, -4.51); `PenBoxTray` (1.45, 0, -4.55); `ReamTray` (2.10, 0, -4.60)
  - `FolderTray` (-1.20, 0, -4.61)
  - `ReamStand` (2.75, 0, -4.66); `ReamToken4` (2.75, 0.49, -4.58); `ReamToken5` (2.75, 0.40, -4.58)
  - `ReamToken` (2.085, 0.85, -4.53); `ReamToken3` (2.085, 1.03, -4.53)
  - `PenBoxToken` (1.30, 0.31, -3.61); `PenBoxToken2` (1.30, 0.38, -3.61)
  - `StapleBoxToken` (0.90, 0.31, -3.60); `StapleBoxToken3` (0.90, 0.65, -3.60)
  - add `DeliveryBay/StockShelving` (-3.60, 0, -4.625)
  - `ShelfCarton` (-3.95, 0.12, -4.60); `ShelfCarton2` (-3.25, 0.58, -4.60); `TopCarton1` (-3.95, 1.86, -4.60); `StockBin1` (-4.00, 1.50, -4.56); `StockBin2` (-3.20, 1.50, -4.56)
  - remove `TopCarton2`, `StockBin3` and `StockBin4`
- **`STANDS`:**
  - (1.80, -4.10) → **(2.50, -4.05)**, reaching `[ReamTray, ReamToken4]`
  - (1.10, -3.95) now lists `[PenBoxTray, StapleBoxTray, PenBoxToken2, StapleBoxToken3]` (no `ReamTray`)
  - (-0.65, -3.95) → **(-0.75, -4.05)**, reaching `[FolderTray, FolderToken3]`
  - (0.10, -3.95) now lists `[FolderToken6]` only
- **Constants:** `C1_STAND` (2.50, 0, -4.05); `C4_BOX_STAND` (-0.75, 0, -4.05); `BAY_STAND`, `C4_FOUND_STAND` and `C4_LEFTOVER_STAND` unchanged.
- **`_check_boxes_off`:** `ShelfCarton` and `ShelfCarton2` must sit inside `DeliveryBay/StockShelving/Body/Collision`; `TopCarton1` disabled only; drop `TopCarton2`.
- **`_check_finishes`:**
  - drop the folder deck strip check (`kraft_dark`)
  - add `FolderToken`-`6` with the `manila` override, `FolderTray` and the three holders to the no-sage list
  - `StockShelving`'s strips stay blank (no overrides)
- **Unchanged:** `INTERACTIVE`, `SUPPLY_LABELS`, `SUPPLY_SCENES`, `FACINGS`, the obstacle, binding, C1 reams, the trolley scan and `_check_folder_facings` (it already uses separate box and found stands).

### Integration test changes (`test_run_check_floors.gd`)

- **`_test_floor_4_shelf_rows_follow_the_held_box`:** one stand no longer reaches all three rows. Use `BAY_STAND` (1.10, 0, -3.95) for `pen_box` and `staple_box`, and `C1_STAND` (2.50, 0, -4.05) for `ream`; keep the empty-hand check at the C3 stand.
- **`_test_floor_4_take_a_pen_box_back_off_the_shelf`:** unchanged. From (1.10, -3.95) it faces `SupplyShelf`'s origin (1.40, -4.35), which points at the pen tray.

### Open questions

| Question | Recommendation |
| --- | --- |
| Ream band and cart panel colour: red, as proposed? | **Plum.** R8 reserves red for "error", which would read as a wrong answer on a puzzle floor. Teal means "information" and is already kept off this floor. Plum (`bin_plum`) is in the kit, reads clearly on white and against terracotta, and does not clash with cobalt or mustard |
| Keep one steel unit, both, or none? | **One, at the left flank (x -3.60).** A second unit has no clean spot: the right flank between the ream stand and the reserve rack is only 0.62 m. One unit keeps the "stockroom" read and the back-left weight (R6) |
| The open floor behind the clerk (x -0.8 to 0.3) | **Keep it empty.** Anything low there sits on her head in the player views (fix round 3). It also separates C4 (left) from C1/C3 (right) |
| The found folder can't be confirmed from its own stand | **Accept.** The player picks it up and walks 1 m to the rack (the box stand confirms), like C2's two stands. If the gameplay engineer prefers one stand for all C4 lots, move the trolley 0.6 m west, which brings its back-left corner and the found folder closer to the rack; that puts the trolley's west end back near the clerk's x line |
| Pen boxes on a slope: two slots, not a stack | **Two slots** (front and back), so both boxes stay visible. The pile "is the number" by slots, as the staple bins are one per bin |
| The ream stand moves to x 2.75, past the board's edge | **Fine.** It stays beside the cart with its delivered reams, clear of the pilaster foot and the rack. The stock row is no longer centred under the board; the counter, clerk and received tray keep the centre line |

## Revision 9 fix round 1 (for the set-dresser)

The room-critic scored the built Revision 9 (`r9_built_*.png`, `r9_zoom_holders.png`): **R3 3, R9 3, R10 3**, everything else 4. The reams and staples read clearly; the folders and the pen holder do not. Blender is not available, so everything here is re-placement and scene material overrides, except the pen cup, which is briefed separately as **needs Blender**.

**How it was checked.** Applied in memory to the built scene (`r9f1_apply.gd`) and rendered as `r9f1b_mock_cam.png`, `r9f1b_mock_top.png`, `r9f1b_mock_left.png` and `r9f1b_mock_right.png`. A scratch copy of the current props test (`test_r9f1.gd`), with the stand changes below and positions skipped, **passes**: collisions, stand spots, C1 reams, the 12-state trolley scan and the 48-state C4 scan. The only failures were the six folder colour checks, which this round changes (#e3c27a → #efcf7c).

### 1. R3: a framed centre and even gaps

The clerk-head rule stays: nothing **low** goes in the strip behind the counter clerk. Both player cameras look through her head onto the floor at about x ±0.5, which is why the open box was moved out in fix round 3. Holders about 0.9 to 1.0 m tall read as a backdrop there, not as clutter on her head: from the player cameras their bases project just above her head. The strip is now **framed symmetrically by the two tall holders' inner edges at x -0.625 and x 0.61**. The two groups around it use one even gap of about 0.2 m:

| Piece | Node | Change | World centre | Footprint x (edge-to-edge gap to the next piece) |
| --- | --- | --- | --- | --- |
| folder stand | `DeliveryBay/FolderStand` | (-2.00, 0, 0) → **(-1.80, 0, 0)** | (-1.80, 0, -4.66) | -2.008 to -1.592 (0.217) |
| folder rack | `DeliveryBay/FolderTray` | (-1.20, 0, 0.05) → **(-1.00, 0, 0.05)** | (-1.00, 0, -4.61) | -1.375 to -0.625 (framed gap 1.235, centred on x -0.01) |
| staple bins | `SupplyShelf/StapleBoxTray` | (-0.70, 0, -0.16) → **(-0.40, 0, -0.16)** | (1.00, 0, -4.51) | 0.61 to 1.39 (0.18) |
| pen tray | `SupplyShelf/PenBoxTray` | (0.05, 0, -0.20) → **(0.40, 0, -0.20)** | (1.80, 0, -4.55) | 1.57 to 2.03 (0.21 to the cart's model, 0.17 to its collider) |
| paper cart | `SupplyShelf/ReamTray` | (0.70, 0, -0.25) → **(1.15, 0, -0.25)** | (2.55, 0, -4.60) | model 2.241 to 2.818, collider 2.20 to 2.82 (0.22) |
| ream stand | `DeliveryBay/ReamStand` | (2.75, 0, 0) → **(3.25, 0, 0)** | (3.25, 0, -4.66) | 3.042 to 3.458 (0.42 to the reserve rack) |
| reserve rack | `Props/BackStock` | origin (4.50, 0, -4.55) → **(4.80, 0, -4.55)** | rack x 3.88 to 5.72 | 0.13 to the back-right planter |
| filing cabinet and plant | `BackStock/FilingCabinet`, `CabinetPlant` | local x -6.3333 → **-6.5333** (keeps world (-5.00, …, -4.50) as `BackStock` moves) | unchanged | - |

`SupplyShelf` stays at (1.40, 0, 0.31). The tray nodes carry their `Row`s and drop spots with them.

**The tokens move with their holders** (locals in `DeliveryBay`):

- `FolderToken` and `FolderToken2`: (-1.80, 0.42 / 0.458, 0.113)
- `FolderBox`: (-1.05, 0, 0.61). It stays in front of the rack, x -1.367 to -0.733, 0.25 m outside the head strip.
- `FolderToken3`, `4`, `5`: (-1.05, 0.11 / 0.072 / 0.034, 0.72)
- `ReamToken`, `2`, `3`: (2.535 / 2.565 / 2.535, 0.85 / 0.94 / 1.03, 0.13)
- `ReamToken4` and `5`: (3.25, 0.49 / 0.40, 0.08)
- `StapleBoxToken`-`3`: (1.20, 0.31 / 0.48 / 0.65, 1.06)
- `PenBoxToken` and `2`: (1.60, 0.31 / 0.38, 1.05)

The trolley, the found folder, the decor steel unit and its stock are unchanged. The stands remain on the outer end of each group (folder stand west of the rack, ream stand east of the cart), because each belongs beside its holder; strict mirrored stands would not fit between the steel unit and the reserve rack.

**Stand spots:**

| Stand | Old | New | Reach | Body clearance |
| --- | --- | --- | --- | --- |
| `C1_STAND` | (2.50, -4.05) | **(2.95, -4.05)** | cart 0.33; delivered reams 0.43 (offset (+0.30, -0.53)) | cart collider 0.32; ream stand 0.40 |
| `BAY_STAND` | (1.10, -3.95) | **(1.40, -3.95)** | staple bins 0.40; pen tray 0.44; staples 0.32; pens 0.31 | trolley 0.23; holders 0.40 |
| `C4_LEFTOVER_STAND` | (-1.80, -4.10) | **(-1.55, -4.10)** | folder stand 0.355; folder rack 0.42 | stand 0.352; rack collider 0.42; floor box edge 0.18 (body off) |
| `C4_BOX_STAND` | (-0.75, -4.05) | **(-0.50, -4.05)** | folder rack 0.45; the box's top folder 0.40 | rack 0.43; box edge 0.23 |
| `C4_FOUND_STAND`, C2, C3 count | unchanged | - | - | - |

**Other checks:**

- **Unloading aisle:** holder fronts z -4.35 to the trolley's back -3.72: 0.63 m, unchanged.
- **Found folder vs the C3 stand:** the found folder at (0.50, -3.75) is now 0.92 m from BAY_STAND. In the first draft it competed with the staple lot for the south-west facing, and that draft failed the trolley scan, so I moved the whole east group right.

### 2. R9 and R10: folders that stand out

- **`FolderTray/Model/folder_rack_mesh`:**
  - surface 0 (`wood_warm`, the cradle) → **`wood_ink_trim` #5a3a22**, the floor's existing sub-resource: a dark walnut in-tray;
  - surface 2 (`wood_ink_trim`, the edge band) → **`paper_warm` #f4ecd8**, a cream lip that frames the pile;
  - surfaces 3 and 4 (steel pedestal, rubber) unchanged.
- **The floor's `manila` sub-resource** (surface 3 on `FolderToken`-`6`): #e3c27a → **#efcf7c**. It stays a file-folder manila but reads lighter and yellower than the kraft box and the terracotta tiles, and clearly apart from the staples' mustard (#c79a35, darker and orange). The manila on the dark cradle has about three times the value contrast of manila on wood.
- **Avoided:** sage, cobalt, mustard and plum. Sage stays at three.

### 3. R9 and R10: the pen tray reads as a sign

Nothing in `objects.txt` says "pens": there is no pen cup, pencil holder or desk organiser scene, and the `pen_box` scene is a counted supply, so decor copies would break R7 and the supplies check. **This needs a model change (needs Blender):**

**Brief: `pen_display_tray`, pen cup (needs Blender; interactables-artist).**

- **Keep:** the size, origin, both slot anchors and the collision exactly as built.
- **Add a pen cup** on a small side bracket at the tray's east edge: a steel cylinder 0.09 Ø × 0.12 tall at about (0.27, 0.92, -0.08), just outside the 0.46 width so it never covers the slots. In it, seven upright pens 0.15 long, ink bodies with cobalt and brass caps, splayed slightly.
- **Emboss a pen pictogram** (one pen drawn at 45°, ink on cobalt) on the blank front face below the slots. No text.
- **Collision:** none on the cup; the existing box still covers the body.
- **Materials:** `paint_steel_warm`, `paint_cobalt`, `ink_outline`, `brass`.
- **Check from both player cameras:** the cup's pens must read above the counter.

Until then the tray keeps its look. Once the player shelves the two pen boxes, their windowed lids show pen caps.

### Optional items taken

- **`BackStock/CabinetPlant`: delete.** From the player cameras it touched the banner. The cabinet reads on its own under the clock. `table_plant.tscn` 6 → 5.
- **The mustard bins:** no decor added. They read already, and the bins are the staple row itself.

### Top-down plan (fix round 1, key rows)

Generated by `plan_r9f1.gd`, with the same legend as Revision 9. `v`/`l` is the folder stand with the leftover folders, `Y` the rack, `S` the staple bins, `N` the pen tray, `A` the paper cart and `r` the delivered reams on the ream stand.

```text
#########################################################  z -5.13 (wall)
#      BBB UUUUUU ..........................RRRRRRR.ppp #  z -4.88
#      BBB UUUUUU . vl YYY     SSS NNAAA.r. RRRRRRR ppp #  z -4.63
#      BBB UUUUUU .            SSS NNAAA. . RRRRRRR ppp #  z -4.38
#      BBB        .  + bbb+           + . .             #  z -4.13
#                 .    bbb  + k +       . .             #  z -3.88
wh                .           TTTsnn    . .            hw  z -3.63
wh                .           TTTTTT    . .            hw  z -3.38
wh                .           TTTTTT    . .            hw  z -3.13
wh               .............TTTTTT.......            hw  z -2.88
```

The rest of the room is as in the fix round 5 plan. Zone 2's outline now runs to x 3.6.

### Props test changes (`test_floor_04_props.gd`, Revision 9 fix round 1)

- **`COUNTS`:** `table_plant.tscn` 6 → 5.
- **`POSITIONS`:**
  - `FolderStand` (-1.80, 0, -4.66); `FolderToken` (-1.80, 0.42, -4.547)
  - `FolderTray` (-1.00, 0, -4.61)
  - `FolderBox` (-1.05, 0, -4.05); `FolderToken3` (-1.05, 0.11, -3.94)
  - `StapleBoxTray` (1.00, 0, -4.51); `PenBoxTray` (1.80, 0, -4.55); `ReamTray` (2.55, 0, -4.60)
  - `ReamStand` (3.25, 0, -4.66); `ReamToken4` (3.25, 0.49, -4.58); `ReamToken5` (3.25, 0.40, -4.58)
  - `ReamToken` (2.535, 0.85, -4.53); `ReamToken3` (2.535, 1.03, -4.53)
  - `StapleBoxToken` (1.20, 0.31, -3.60); `StapleBoxToken3` (1.20, 0.65, -3.60)
  - `PenBoxToken` (1.60, 0.31, -3.61); `PenBoxToken2` (1.60, 0.38, -3.61)
  - `BackStock/OpenRack` (4.80, 0, -4.55); `FilingCabinet` stays (-5.00, 0, -4.50)
- **`STANDS` keys:** (2.50, -4.05) → **(2.95, -4.05)**; (1.10, -3.95) → **(1.40, -3.95)**; (-1.80, -4.10) → **(-1.55, -4.10)**; (-0.75, -4.05) → **(-0.50, -4.05)**. The paths are unchanged.
- **Constants:** `C1_STAND` (2.95, 0, -4.05); `BAY_STAND` (1.40, 0, -3.95); `C4_LEFTOVER_STAND` (-1.55, 0, -4.10); `C4_BOX_STAND` (-0.50, 0, -4.05).
- **`_check_finishes`:**
  - the folder manila check changes from #e3c27a to **#efcf7c**;
  - add `FolderTray/Model/folder_rack_mesh` surface 0 = `wood_ink_trim` #5a3a22 and surface 2 = `paper_warm` #f4ecd8;
  - the no-sage list is unchanged.
- **Unchanged:** `CONTAINERS`, `ROWS`, `SPOT_SPANS` (only x and z move), `FACINGS`, `_check_boxes_off`, the obstacle and `_check_folder_facings`.

### Integration test (`test_run_check_floors.gd`, Revision 9 fix round 1)

- **`_test_floor_4_shelf_rows_follow_the_held_box`:** the C3 stand changes from (1.10, 0, -3.95) to **(1.40, 0, -3.95)** (pen box and staple box), and the C1 stand from (2.50, 0, -4.05) to **(2.95, 0, -4.05)** (ream).
- **`_test_floor_4_take_a_pen_box_back_off_the_shelf`:** the stand changes to **(1.40, 0, -3.95)**. It faces `SupplyShelf`'s origin (1.40, -4.35), straight north between the staple bins and the pen tray. A held pen box still picks the pen tray (held-kind rule). **Check on the build** that the empty-hand pick still targets the pen tray rather than the staple bins. If it picks the staple bins, face the pen tray's own position instead of the shelf origin.

## Revision 9 fix round 2 (for the set-dresser; approved by the user)

The room-critic scored fix round 1 as built: **R5 3**, **R10 3**, everything else 4. The user (2027-01-01) added two changes in the same round, both approved:

- C2's 4 leftover visitor forms start already stacked in the forms tray, the way C1's 3 leftover reams start on the cart.
- C4's 2 leftover folders start in the folder rack.

**C3 is unchanged** (the user's decision): the pen tray and staple bins start empty, and the player still unloads the pens and staples from the trolley.

Placement and scene metadata only; no Blender. The pen cup stays a "needs Blender" brief (fix round 1).

**How it was checked.** Applied in memory to the built fix-round-1 scene (`r9f2_apply.gd`) and rendered as `r9f2_mock_cam.png`, `r9f2_mock_left.png` and `r9f2_mock_right.png`. A scratch copy of the current props test (`test_r9f2.gd`) with the test changes below **passes**: counts, collisions, stand spots, finishes, C1 reams, the trolley scan and the C4 scan (now 16 states). After `reset_room_objects` the **form tray opens with 4 and the folder rack with 2**.

### 1. R10: the delivered folders on top of the delivery box

The three delivered folders lay at y 0.03 to 0.11 inside the open box, whose rim is at 0.30, so from both player cameras the box read as empty. **The folder box becomes a closed carton with the folders stacked on its lid.** It keeps its node name and role: it is still "the delivery box" the 3 folders came in, and C4's box lot is still `FolderToken3` to `5`.

| Node | Change | World | Collision |
| --- | --- | --- | --- |
| `Props/DeliveryBay/FolderBox` | **swap the instance** from `cardboard_box_open.tscn` to `cardboard_box.tscn` (closed, taped, `Text` empty); keep the node name and the transform `Transform3D(0.9, 0, 0, 0, 0.9, 0, 0, 0, 0.9, -1.05, 0, 0.61)` | (-1.05, 0, -4.05); about x -1.265 to -0.835, z -4.22 to -3.88, lid at y 0.314 | `Body/Collision` **disabled** (Editable Children), as before |
| `FolderToken3`, `4`, `5` | local (-1.05, 0.11 / 0.072 / 0.034, 0.72) → **(-1.05, 0.426 / 0.388 / 0.35, 0.72)**, rotation as built (flat) | a neat stack of three on the lid, top at about 0.45 | no |

From both player cameras (`r9f2_mock_left.png`, `r9f2_mock_right.png`) the manila stack reads on the box top. The box stays 0.25 m outside the clerk-head strip.

- **C4 box stand (-0.50, -4.05)**, unchanged: folder rack 0.45, the top delivered folder 0.40 (same x as before).
- **The C4 scan** passes in the mock.

### 2. R5: the reserve rack off the planter

- **`Props/BackStock`:** origin (4.80, 0, -4.55) → **(4.65, 0, -4.55)**. The rack now covers x 3.73 to 5.57: 0.27 m to the ream stand (3.458) and 0.29 m to the back-right planter (5.86).
- **`BackStock/FilingCabinet`:** local x -6.5333 → **-6.4333**, so it stays at world (-5.00, 0, -4.50). (`CabinetPlant` was deleted in fix round 1.)

### 3. C2: the 4 leftover forms start in the forms tray

- **How C1 does it:** `token_and_tray_actions.gd` `place_start_tokens` walks the tokens bottom-first (the reverse of the scene's top-first order). It puts each token whose `start_tray` meta names a bound tray id into that tray, and a taken-back leftover returns there. The meta value is the **tray's object id**, the node name in snake case (C1 uses "ream_tray").
- **The 4 starting forms:** `FormToken`, `FormToken2`, `FormToken3`, `FormToken4` ("Leftover Form") get **`metadata/start_tray = "form_tray"`**. The `interactive_objects` order (`FormToken4` … `FormToken`, top first) puts `FormToken` on `DropSpot1` and `FormToken4` on `DropSpot4`.
- **Author them on the tray's drop spots** (the code re-seats them at bind anyway), keeping their scale 1.5, unturned. `FormTray` sits at `FormsDesk` local (0, 0.903, 0.215) at scale 1.35, and `form_tray.tscn`'s `DropSpot1`-`4` are at (-0.181 / -0.081 / 0.019 / 0.119, 0.138, -0.032):

  | Token | Local in `Props/FormsDesk` | World |
  | --- | --- | --- |
  | `FormToken` | **(-0.245, 1.089, 0.172)** | (4.255, 1.089, -0.978) |
  | `FormToken2` | **(-0.110, 1.089, 0.172)** | (4.390, 1.089, -0.978) |
  | `FormToken3` | **(0.025, 1.089, 0.172)** | (4.525, 1.089, -0.978) |
  | `FormToken4` | **(0.160, 1.089, 0.172)** | (4.660, 1.089, -0.978) |

- **The 3 delivered forms stay separate**, like the delivered reams on their stand. `FormToken5`, `6`, `7` ("New Form") stay on the pad at the desk's east end, (5.25, 0.903 / 0.915 / 0.927, -0.935), unchanged. The desk's west end is now clear.
- **C2 stands:**
  - (5.25, -0.45) still reaches the tray (0.45) and the pad (`FormToken7`, 0.33).
  - (3.75, -0.45) now only has to reach the tray (0.45), to confirm 4 from the west.
- **Play:** the player confirms 4 at the tray (Enter), then carries the 3 new forms onto the stack and confirms 7.

### 4. C4: the 2 leftover folders start in the folder rack

- **The 2 starting folders:** `FolderToken` and `FolderToken2` ("Leftover Folder") get **`metadata/start_tray = "folder_tray"`**. `FolderToken` goes on `DropSpot1` and `FolderToken2` on `DropSpot2`.
- **Author them there with the drop spot's basis** (the flat folder at 0.85, +20° about X, front down):

  | Token | Local in `Props/DeliveryBay` | World |
  | --- | --- | --- |
  | `FolderToken` | **(-1.17, 0.85, 0.05)** | (-1.17, 0.85, -4.61) |
  | `FolderToken2` | **(-0.83, 0.85, 0.05)** | (-0.83, 0.85, -4.61) |

- **`FolderStand`: delete.** An empty side table beside the rack would read as a stray piece. With the leftovers on the rack, its C4 job is gone. The rack then stands alone west of the framed centre, 1.4 m from the decor steel unit.
- **`C4_LEFTOVER_STAND` (-1.55, -4.10): retire.** There is no leftover lot to pick up any more.
- **Play:** the player confirms 2 at the rack (from the C4 box stand, rack 0.45). Then they add the 3 from the delivery box (5) and the 1 found behind the trolley (6).
- **The Explain answer still shows in the room:** the rack (left), the box (delivered) and the floor behind the trolley (found).

**Both new openings mirror C1**, so every C1-C4 line now starts from stock already on its holder, except C3 (the user's decision): the paper cart 3, the forms tray 4, the folder rack 2.

### Props test changes (`test_floor_04_props.gd`, Revision 9 fix round 2)

- **`COUNTS`:** `cardboard_box_open.tscn` 1 → 0; `cardboard_box.tscn` 13 → 14; `side_table.tscn` 5 → 4 (the folder stand goes).
- **`POSITIONS`:**
  - `FolderToken3` (-1.05, 0.426, -3.94)
  - `FolderToken` (-1.17, 0.85, -4.61)
  - `FormToken` (4.255, 1.089, -0.978); `FormToken4` (4.660, 1.089, -0.978)
  - `BackStock/OpenRack` (4.65, 0, -4.55)
  - remove `FolderStand`
- **`STANDS`:**
  - (3.75, -0.45) now lists `["FormsDesk/FormTray"]` only
  - remove the (-1.55, -4.10) key
- **Constants:** remove `C4_LEFTOVER_STAND`.
- **`FOLDER_LOTS`:** remove `&"stand"`.
- **`_check_folder_facings`:**
  - drop the stand dimension (box 0-3 × found 0-1 × bay cleared or not: 16 states);
  - drop `at_stand` and the `&"stand"` entry in the picks.
- **`_check_finishes`:** remove `FolderStand` from the `side_table_body` `wood_ink_trim` loop (keep `ReamStand`).
- **`_check_supplies`:** the folder box's body must still be off. The path `Props/DeliveryBay/FolderBox/Body/Collision` is unchanged and `cardboard_box.tscn` has it.
- **New, mirroring `_check_c1_reams`:**
  - After `reset_room_objects`, `form_tray` holds 4 and `folder_tray` holds 2.
  - A taken-back leftover form or folder returns to its tray (the count stays 4 or 2).
- **Unchanged:** `SUPPLY_LABELS` ("Leftover Form" 4, "Leftover Folder" 2), `INTERACTIVE` (already top first), `CONTAINERS`, `SPOT_SPANS`, C1 reams, the trolley scan.

**`test_start_tray_tokens.gd`:** no change needed. It is a generic headless test with its own room and the ream case. A form or folder case could be added, but the floor props test above covers floor 4.

### Integration test (`test_run_check_floors.gd`, for the gameplay engineer)

- **C2:** with only the 4 starting forms in the tray, C2 must **fail** (as C1 fails with only the 3 starting reams). It passes after `FormToken5`-`7` are added (7).
- **C4:** with only the 2 starting folders in the rack, C4 must fail. It must still fail after the 3 box folders (5), and pass after the found folder (6).
- **Existing steps that need updating:**
  - The current steps place `folder_token` 1 to 5 from outside the rack, but tokens 1 and 2 now start inside it. Place 3 to 5, then 6.
  - Any C2 step that places `form_token` 1 to 4 should likewise place only 5 to 7.
- **Wording:** the hover labels and Pip's lines are a separate task for the gameplay engineer.

## Revision 9 fix round 3: the forms tray (set-dresser, 2027-01-01)

The user: the forms look broken. In the editor the 4 leftover forms lay flat and unturned at the drop-spot centres, 0.135 m apart but 0.214 m wide, so they merged into one wide lined sheet floating mid-tray, cut by the tray's six brass slot wires (part of `form_tray.glb`, not a fault). At runtime bind re-seats them upright on `DropSpot1`-`4`, so the game looked right. The tray's front edge also overhung the desk's rounded front rim, and the desk's ink outline (native y 0.606 at z 0.26) poked through its base.

- **`FormTray`:** `FormsDesk` local z 0.215 → **0.185**, world (4.50, 0.903, **-0.965**). Its front edge is now at world z -0.78, 5 mm behind the flat top's edge. `Body/FrontCollision` local z 0.163 → **0.1852**, so the panel keeps its world spot 5 mm in front of the desk face.
- **`FormToken`-`4`: author them with the drop spot's full transform**, like C4's folders: the tray's 1.35 times the spot's lean, which is exactly where bind puts them. Basis `Transform3D(-1.169135, -0.634292, 0.230864, 0, 0.461727, 1.268586, -0.675, 1.098627, -0.399867, …)`:

  | Token | Local in `Props/FormsDesk` | World |
  | --- | --- | --- |
  | `FormToken` | **(-0.245, 1.089, 0.142)** | (4.255, 1.089, -1.008) |
  | `FormToken2` | **(-0.110, 1.089, 0.142)** | (4.390, 1.089, -1.008) |
  | `FormToken3` | **(0.025, 1.089, 0.142)** | (4.525, 1.089, -1.008) |
  | `FormToken4` | **(0.160, 1.089, 0.142)** | (4.660, 1.089, -1.008) |

- **Unchanged:** the `FormToken5`-`7` pad, labels, metas, `interactive_objects`, the C2 stands (the tray's nearest corner goes from 0.45 to 0.47 m from each, inside the test's 0.5 m reach).
- **Props test:** `POSITIONS` `FormTray` (4.5, 0.903, -0.965), `FormToken` and `FormToken4` z -1.008; a new `_check_start_forms` checks that each leftover form stands on its `DropSpotN`.

## Missing models

Two new models, both for the `environment-artist`. One shared shelving model serves both challenge shelves, so the pair is a true matched set and only one asset is built.

### `stock_shelving` (new, STO-02 variant): metal stockroom shelving

| Item | Brief |
| --- | --- |
| Purpose | Floor 4's two challenge shelves: the C4 folder shelf (`FolderTray`) and the three-row supply shelf (`SupplyShelf`), standing side by side as one steel stock wall. Reads at a glance as stockroom shelving, not office furniture |
| Files | `art_source/world/objects/stock_shelving.blend`, `features/world/assets/objects/stock_shelving.glb`, `features/world/scenes/objects/stock_shelving.tscn`; add to `objects.txt`. Rebuild `supply_shelf.tscn` on the new GLB (below) |
| Size | 1.65 W × 1.90 H × 0.55 D, built at final size (placed at 1.0). Origin at the base centre, front +Z |
| Silhouette | Boltless steel shelving: four slim upright posts (L-angle, 0.04 × 0.04) running the full 1.90, with small `rubber_dark` feet and flat caps; five steel decks with a folded front lip; an open back with one flat-bar X brace across the top two bays and one across the bottom two (no back panel, so the wall reads through). Keyhole slots on the front faces of the posts as a few sparse dark notches (every 0.23 m, no fine pattern). Chunky, low-poly, storybook bevels |
| Decks | Deck top surfaces at y **0.12, 0.58, 1.04, 1.50, 1.86** (pitch 0.46 for the four working decks; the top deck sits just under the 1.90 post caps). Each deck is 0.03 thick and spans the full 1.57 between the posts; its steel is 0.52 deep and front-flush, with a front lip that hangs 0.08 below the deck top, flush with the posts' front face (lip front at z +0.275), so the clear height from a deck top to the lip above is 0.38 (the deck underside is 0.43 above). The collision box keeps the full 0.55 depth |
| Label strips | One painted strip on each deck's lip: 0.80 wide × 0.06 tall, centred, 0.003 proud. Plain colour, **no text, no pictogram**. Native colour `paper_warm` (a blank label); floors recolour it per deck |
| Mesh split (needed by the rows) | separate mesh objects: `stock_shelving_frame` (posts, feet, caps, braces) and `stock_shelving_deck_1` … `stock_shelving_deck_5` (each deck with its lip and strip). Each deck mesh has three surfaces in this order: 0 steel (`paint_steel_warm`), 1 `ink_outline`, 2 the strip (`paper_warm`), so a scene overrides the strip with surface 2 |
| Materials (shared kit) | `paint_steel_warm` #7b7d74, matte, about 0.48 albedo (posts, decks, braces; a new kit material added in fix round 1, replacing `paint_cool_grey` #aab4bf), `rubber_dark` #40332b (feet), `ink_outline` #5a3217 (edges), `paper_warm` #f4ecd8 (blank strips). No sage, no wood |
| Anchors | `stock_shelving_deck_1_anchor` … `_deck_5_anchor` at (0, deck top y, 0): (0, 0.12, 0), (0, 0.58, 0), (0, 1.04, 0), (0, 1.50, 0), (0, 1.86, 0) |
| Collision | `stock_shelving.tscn`: `Node3D` root `StockShelving`, `Model` (the GLB), `Body` (`StaticBody3D`) with one `Collision` box 1.65 × 1.90 × 0.55 at (0, 0.95, 0). No other collider |
| Readability check | From the floor 4 PreviewCamera, the front face of an item standing at a deck's front edge must stay visible under the deck above, and the strips must read as colour bars at about 10-15 px |

**`supply_shelf.tscn`, rebuilt on `stock_shelving.glb` (the `set-dresser` or the `environment-artist`, whoever owns object scenes):** keep the file, its UID, the root name `SupplyShelf`, and the three row nodes with their metadata (`object_label`, `variable_key`, `hide_value_readout` stay in this scene). Point `Model` and each row's `Row` at `stock_shelving.glb`. `Model` shows `stock_shelving_frame`, `_deck_4` and `_deck_5` and hides decks 1-3. Move the rows and drop spots to the values in the "supply unit's rows" table. Set the three strips (surface 2) on the `Row` deck meshes: deck 3 `kraft_body`, deck 2 `paint_cobalt`, deck 1 `paint_mustard`. Replace the collision box with 1.65 × 1.90 × 0.55 at (0, 0.95, 0). **The existing `ReamTray`, `PenBoxTray`, `StapleBoxTray` nodes and their `Row` children can stay**: only `Row`'s instanced GLB, the Editable Children visibility lines (new mesh names) and the transforms change, so every node path and the binding of the rows inside the instanced shelf are unchanged. The folder shelf's `DropSpot1`-`7` stay as children of `FolderTray` in the floor scene, re-placed.

**Retire** `supply_shelf.glb` and `art_source/world/objects/supply_shelf.blend` only after the build passes (nothing else uses them).

### `workbench` (new, FUR-03 variant): stockroom packing bench

| Item | Brief |
| --- | --- |
| Purpose | Floor 4's intake bench, where the last drop is unpacked beside its pallet. It must read at once as a stockroom or packing work table, not a plain table. Its collision box is also half of the obstacle: with the pallet it shuts the short aisle |
| New model, not a redesign | `work_table` stays as it is: floors 5 (`Dispatch/DispatchTable`, `OrdersDesk/Desk`, with trays, a laptop and a chair) and 7 (`RecordsTable/WorkTable`, `ReconTable/TableLeft` and `TableRight` side by side, with a counter on top) use it as a plain table, and a back rail would clash with what they place on and between them. `test_floor_05_props.gd` counts 2 `work_table.tscn` |
| Files | `art_source/world/objects/workbench.blend`, `features/world/assets/objects/workbench.glb`, `features/world/scenes/objects/workbench.tscn`; add to `objects.txt` |
| Size | Authored in `work_table`'s native frame so it drops into the scaled `IntakeTable` group at the same transform (the carton moves only to clear the mat, see "Zone 1: the workbench"): **1.62 W × 0.82 D, worktop top at y 0.62, back rail top at y 0.93** (placed at 1.5: 2.43 × 1.23, top 0.93, rail 1.40). Long side along X, front +Z, origin at the base centre. Its footprint stays inside x ±0.81, z ±0.41 |
| Silhouette | Heavy and square: a **thick butcher-block worktop** (0.06 native, 0.09 placed) with a dark edge band; a **steel tube frame** (square legs about 0.035 native, a front and back rail under the top); a **lower shelf** at y 0.205 (a steel deck matching the shelving's decks); small `rubber_dark` feet. On the back edge (-Z), two slim steel uprights rise to 0.93 and hold a **pegboard rail** (a panel about 1.50 × 0.24, y 0.66 to 0.90, a sparse grid of about 9 × 3 dark holes) |
| Baked dressing (decor only, nothing interactive, nothing counted) | On the pegboard, from -X to +X: a tape gun (dispenser with a kraft tape roll), a pair of scissors, a box cutter, a coil of twine on a hook, a tape measure. A **cutting mat** at model x 0.25 to 0.75, 0.50 wide, top y 0.622 (flat, `rubber_dark` with 3-4 `paper_warm` grid lines); placed, it lies at world z -1.875 to -1.125, north of the floor's closed carton (z -0.735 to -0.165, at `IntakeTable` local (0, 0.62, 0.20)), which stays clear of it. On the lower shelf: a neat bundle of 4-5 flattened carton sheets (`kraft_body` / `kraft_dark`, about 0.90 × 0.55 × 0.05 native) and one roll of bubble wrap lying along X |
| Materials (shared kit) | `wood_warm` (worktop), `wood_ink_trim` (edge band), `paint_cool_grey` (frame, uprights, lower deck, scissor and cutter blades), `kraft_body` (pegboard, tape roll, twine, carton sheets), `kraft_dark` (sheet edges), `rubber_dark` (feet, mat, tool grips), `brass` (pegboard hooks, tape-gun axle), `paper_warm` (mat lines, bubble wrap), `ink_outline`. **No sage** (floor 4 keeps sage at three) and no `paper_highlight` yellow (yellow means attention) |
| Anchors | `workbench_top_anchor` (0, 0.62, 0) and `workbench_shelf_anchor` (0, 0.205, 0), the same as `work_table`'s, plus `workbench_clear_zone_anchor` (-0.40, 0.62, 0), inside the clear part of the top (x -0.81 to 0.247, west of the cutting mat) |
| Collision | `workbench.tscn`: `Node3D` root `Workbench`, `Model`, `Body` with one `Collision` box **1.62 × 0.64 × 0.82 at (0, 0.32, 0)**, exactly `work_table`'s, so the obstacle check, the lift-landing and overlap checks are unchanged. The pegboard and tools have no collider |
| Placement on floor 4 | in `IntakeTable` (scale 1.5) as `WorkTable`, turned +90°: the front faces the alternate aisle (east), the pegboard stands on the pallet side (west) facing the aisle and the camera's side of the room |

Everything else reuses existing object scenes.

## Decisions and open questions

### Id-to-variable mapping (unchanged)

| Container | Object id | Kind | `variable_key` | Start | Supplies | Expected |
| --- | --- | --- | --- | --- | --- | --- |
| `DeliveryBay/SupplyShelf/ReamTray` | `ream_tray` | `ream` | `paper_reams` | 3 (opening stock) | `ReamToken`-`3` on the shelf; `ReamToken4`, `5` on the ream stand | 5 |
| `FormsDesk/FormTray` | `form_tray` | `form` | `visitor_forms` | 0 | `FormToken`-`4`; `FormToken5`-`7` | 7 |
| `DeliveryBay/SupplyShelf/PenBoxTray` | `pen_box_tray` | `pen_box` | `pen_boxes` | 0 | `PenBoxToken`, `2` | 2 |
| `DeliveryBay/SupplyShelf/StapleBoxTray` | `staple_box_tray` | `staple_box` | `staple_boxes` | 0 | `StapleBoxToken`-`3` | 3 |
| `SupplyCounter/BoxTray` | `box_tray` | `box` | `boxes_delivered` | 0 | `BoxToken` (endless) | 5 |
| `DeliveryBay/FolderTray` | `folder_tray` | `folder` | `manila_folders` | 0 | `FolderToken`-`6` | 6 |

No code change is needed.

### Props test changes (`test_floor_04_props.gd`, gameplay-engineer)

- **`COUNTS`:** `open_rack.tscn` 2 → 1; add `stock_shelving.tscn`: 1; `supply_shelf.tscn` stays 1; `work_table.tscn` 1 → 0; add `workbench.tscn`: 1; `cardboard_box.tscn` 10 → 11 (the shelf carton). Everything else unchanged (`floor_lamp.tscn` 3, `side_table.tscn` 4, `filing_cabinet.tscn` 1).
- **`ROWS`:** `ReamTray` → `stock_shelving_deck_3`, `PenBoxTray` → `stock_shelving_deck_2`, `StapleBoxTray` → `stock_shelving_deck_1` (item scenes unchanged).
- **`_check_shelf`:** the shelf `Model` should show exactly `stock_shelving_frame`, `stock_shelving_deck_4`, `stock_shelving_deck_5` (compare sorted). The one-collider, no-row-collider, row-metadata and "fits under the row above" checks are unchanged.
- **`SPOT_SPANS`:** `ReamTray` [1.04, 1.32, 1.0]; `PenBoxTray` [0.58, 0.58, 1.0]; `StapleBoxTray` [0.12, 0.12, 1.0]; `FolderTray` [1.06, 1.174, 0.85]; `BoxTray` unchanged in y [0.933, 1.461, 1.1].
- **`POSITIONS`** (world):
  - `Props/IntakeTable/WorkTable` (-4.45, 0, -0.75); `Props/IntakeTable/Carton` (-4.45, 0.93, -0.45)
  - `Props/DeliveryBay/BayLamp` (-6.4, 0, -4.55) (unchanged)
  - `FolderStand` (-2.05, 0, -4.66); `FolderToken` (-2.05, 0.42, -4.547)
  - `FolderTray` (-0.85, 0, -4.60)
  - `Trolley` (0, 0, -3.30)
  - `FolderBox` (-0.35, 0.31, -3.34); `FolderToken3` (-0.35, 0.42, -3.28); `FolderToken6` (-0.90, 0.03, -3.75)
  - `ReamToken4` (2.05, 0.47, -4.58); `ReamToken5` (2.05, 0.40, -4.58)
  - `PenBoxToken` (0.20, 0.31, -3.61); `PenBoxToken2` (0.20, 0.37, -3.61)
  - `StapleBoxToken` (0.50, 0.31, -3.60); `StapleBoxToken3` (0.50, 0.55, -3.60)
  - `SupplyShelf` (0.85, 0, -4.60); `ReamTray` (0.85, 1.04, -4.60); `PenBoxTray` (0.85, 0.58, -4.60); `StapleBoxTray` (0.85, 0.12, -4.60)
  - `ReamStand` (2.05, 0, -4.66); `ReamToken` (0.835, 1.04, -4.46); `ReamToken3` (0.835, 1.18, -4.46)
  - add `Props/DeliveryBay/ShelfCarton` (-1.25, 0.12, -4.58)
  - `SupplyCounter/Counter` (0, 0, -1.15); `Rug` (0, 0, -1.40); `BoxTray` (0, 0.90, -0.96); `DeliveryNote` (-0.6, 0.90, -0.80); `BoxToken` (0.6, 0.90, -0.85); `DeskPlantLeft` / `Right` (∓1.95, 0.90, -1.35); `CounterChair` (0, 0, -2.00); `CounterLaptop` (0, 0.90, -1.39)
  - `BackStock/OpenRack` (-5.0, 0, -4.65); `BackStock/FilingCabinet` (4.9, 0, -4.45)
  - `FormsDesk/Desk` (4.5, 0, -1.15); `FormTray` (4.5, 0.903, -0.935); `FormToken` (3.75, 0.903, -0.935); `FormToken4` (3.75, 0.939, -0.935); `FormToken5` (5.25, 0.903, -0.935); `FormsLaptop` (4.5, 0.903, -1.39); `FormsChair` (4.5, 0, -2.00)
  - `Coworkers/RearClerk` (0, 0.12, -1.95); `Coworkers/FrontClerk` (4.5, 0.12, -1.95)
- **`FACINGS`:** unchanged (`WorkTable` (1, 0, 0), `Trolley` (1, 0, 0), `PenBoxToken` (0, 0, 1), `ReamToken4` (0, 0, 1), `FilingCabinet` (0, 0, 1), and the rest).
- **`STANDS`, keys only (the paths each must reach are unchanged):** (-3.20, -4.20) → **(1.80, -4.10)**; (-4.10, -4.05) → **(0.25, -3.95)**; (0.45, -1.30) → **(0.45, -0.45)**; (3.75, -1.30) → **(3.75, -0.45)**; (5.25, -1.30) → **(5.25, -0.45)**; (-5.59, -4.23) → **(-1.80, -4.10)**; (-4.70, -4.05) → **(-0.35, -3.95)**.
- **Constants:** `C1_STAND` (1.80, 0, -4.10); `BAY_STAND` (0.25, 0, -3.95); `C4_BOX_STAND` (-0.35, 0, -3.95); `C4_LEFTOVER_STAND` (-1.80, 0, -4.10).
- **`_check_finishes`:** drop `Props/DeliveryBay/FolderTray/Model/open_rack_body` from the wood check (keep `BACK_RACK`); add `FolderTray/Model/stock_shelving_deck_3` surface 2 = `kraft_dark` #8e6438; add `Props/DeliveryBay/FolderTray` and `Props/IntakeTable/WorkTable` to the no-sage list (`SHELF` is already there).
- **`_check_boxes_off`:** add `DeliveryBay/ShelfCarton/Body/Collision` (must be disabled and inside `DeliveryBay/FolderTray/Body/Collision`'s box).
- **Unchanged:** `CONTAINERS`, `INTERACTIVE`, `SUPPLY_LABELS`, `_check_obstacle` (path `IntakeTable/WorkTable` kept; the gap becomes 0.375), `_check_c1_reams`, `_check_facings`, `_check_folder_facings`, `_check_collisions`, `_check_player`, `_check_binding`.

The floor 4 part of `test_run_check_floors.gd` needs one change: its floor 4 stand spot becomes (0.25, 0, -3.95), the new `BAY_STAND`. `test_floor_05_props.gd` is untouched (`work_table` stays).

### Facing scans

The props test passes on the build, including its three facing scans (the C1 reams' 2-of-8 facings, the 12-state trolley scan and the 48-state C4 scan). If a later change makes a scan fail:

| Failing check | First fix |
| --- | --- |
| C1: a delivered ream wins fewer than 2 facings | move `ReamToken4`/`5` 0.05 forward on the stand (local z 0.13), or C1_STAND to (1.80, -4.05) |
| Trolley scan: a pen or staple top is not picked | move the lot 0.05 m along X away from the other lot (pens to x 0.15 or staples to x 0.55) |
| C4: the box's top folder is not picked | move `FolderToken3`-`5` 0.08 north inside the box (local z 1.30; footprint z -3.58 to -3.35, still inside the box's north wall), 0.37 from C4_BOX_STAND. The box is already on the deck's north edge and the spot is already 0.23 from the trolley, so neither can move |

### Decisions

| Topic | Decision or question | Recommendation |
| --- | --- | --- |
| One model or two for the shelves | The supply shelf needs three separately highlightable rows; the folder shelf is one container | **One shared `stock_shelving` GLB** with one mesh per deck, used directly by `stock_shelving.tscn` (folder shelf) and through the rebuilt `supply_shelf.tscn` (rows). A matched pair, one asset, and the rows keep their proven `Row` pattern |
| Shelf size | about 1.5× of 1.10 × 1.285 | **1.65 × 1.90 × 0.55** (1.5 × 1.48 × 1.31). Depth stays at 0.55, the low end of the brief: deeper would push the trolley into the counter clerk's chair |
| Paper on an open top vs a deck | Revisions 5-7 put paper on the open top at 1.24 | **Deck 3 (1.04) for both paper and folders.** The new top (1.86) is out of reach and its pile would overlap the board. At 1.04 both piles are at working height on one line, at the deck's front edge |
| Where the stock wall goes | the user: "put the supply shelf in the center" | **A matched pair centred on x 0, under the board and behind the counter clerk**, rather than one unit centred and the other flanking: the trolley has to stand in front of both units (each lot in front of its unit), so the units must be side by side. The stands at ±2.05 frame the pair within the board's width |
| Counter and forms desk forward 0.85 m | the trolley (0.84 deep) plus the 0.60 unloading aisle did not fit between the shelves and the clerk's chair | **Move both desks and their clerks to z -1.15**, keeping one front line. The trolley-to-chair gap is 0.46 m. The C2 and C3 stand spots move with their desks. This also answers the revision 7 critic's "front third empty" note |
| Reserve rack and cabinet | the old bay corner (back left) would be empty, and the forms cabinet beside a desk that moved forward would end up in front of a window | **Reserve rack to the back left under the clock (x -5.00); cabinet to the back wall under the emblem (x 4.90).** Three tall pieces along the back wall, left, centre and right, each under its own wall feature. If the user prefers the rack to stay on the right, swap the cabinet back to the window pier at (6.20, -2.20) and leave the back left to the bay lamp, but expect a weaker R6 |
| Bay lamp | it marked the old bay's corner | **Keep it in the back-left corner** (same world spot) as accent 1 beside the reserve rack. It stays in `DeliveryBay` only to keep its node path; regrouping it (and the cabinet into `FormsDesk`) is optional tidying and would change the test paths |
| Board coverage | the 1.90 steel covers the board's ledge and its blank lower 0.25 m in the camera view | **Accept.** The title and the floor word stay clear. If the critic marks R10 down, lower the shelving's posts to 1.80 (top deck 1.76): it covers only the ledge |
| `work_table` redesign vs new model | the user asked to change the work table | **New `workbench` model, floor 4 only**, with `work_table`'s collision and native frame. Floors 5 and 7 keep `work_table` |
| Workbench node name | the obstacle check and positions use `IntakeTable/WorkTable` | **Keep the node name `WorkTable`** and swap only its instance. Rename to `Workbench` later together with the test, if wanted |
| Workbench steel after fix round 1 | the shelving moved to `paint_steel_warm` #7b7d74; the workbench brief (and, if built that way, the model) still uses `paint_cool_grey` for its frame, uprights and lower deck | **Match it:** recolour the workbench's steel to `paint_steel_warm` when the `environment-artist` next touches it, so the room has one steel. Not needed for any critic score; no test checks it |
| Guide and asset guide text (owners' files) | `floor-asset-guide.md`'s floor 4 row, its `supply_shelf.tscn` row and its floor 4 `Props` table describe the old wooden shelves on the back-left wall, the bench as `work_table`, and the back rack on the right | Update after the build: "a centred steel stock wall of two `stock_shelving` units (folder shelf, three-row supply shelf) under the board behind the counter clerk, the trolley parked parallel in front; a packing `workbench` as the intake bench; the reserve rack back left under the clock". The challenge guide needs no change: "the stand beside it", "found behind the trolley" and "three-row supply shelf" still hold |
