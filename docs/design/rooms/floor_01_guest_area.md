# Floor 1: Guest Area, room layout

| Detail | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_01_guest_area.tscn` |
| Room shell and lighting | `room_shell_lounge.tscn` (`RoomShellLounge`), `lighting_golden.tscn` (`LightingGolden`), `PreviewCamera` |
| Floor manager | the Director (`director.tscn`, node `Director` at the floor root, scale 1.34 like Pip and the player, `seated` and `using_computer` on) types at a laptop in their own cubicle at (4.1, 0.12, -3.45), facing the camera. The player cannot walk through the Director, who has no part in the challenges. The cubicle is `Props/DirectorCubicle` at (4.1, 0, -2.75), scale 1.5: `Desk`, `Chair`, `PartitionBack`, `PartitionSide` (window side; the reception side is open), `FileFolder` and `Laptop` |
| Player | the Operations Manager (`operations_manager.tscn`, node `OperationsManager` at the floor root) starts at the lift landing (-6.2, 0, 0.5), scale 1.34, `walk_speed` 1.55 and `collide_with_world` on, the same as floor 2, so the shell walls, the lounge planters and the props stop it |
| Coworker | Pip (`pip.tscn`, node `Pip` at the floor root) waits on the open floor between the counter and the lounge rug at (1.9, 0, 2.2), scale 1.34 like the player, facing the camera with the scene's small 0.1 m stroll. No collision and no part in the challenges |
| Theme | `features/world/resources/office/themes/floor_01_guest_area.tres` (walls cream #e8ddc8, tiles warm terracotta, trim sage #789278) |
| Concept | Variables and assignment |
| Status | Approved and built. Revision 3 added a physical spot for every challenge step: three empty drop trays and a lettered token supply on a table in front of the counter. Revision 4 (after the revision-3 review) adds a letter to each tray, gives the C2, C4 and C1 drop positions, and removes the staff-side forms. Revision 5 gives each token kind its own recognisable model in place of `number_token`: a standing paper-doll guest figure (`guest_token`), a flat ID badge (`badge_token`) and a flat round "hello" visitor sticker (`visitor_token`). Revision 6 (the user's choice) makes the visitor sticker a speech bubble printed "HI", and moves the sticker column to local x 0.355. The set-dresser rebuilds from revision 6 |
| Test | `features/world/tests/unit/objects/test_floor_01_props.gd` |

## Story

**A warm guest lounge opening for its first visitors: the visitor register stands on the left, the reception counter waits on the centre line under the floor board, four chairs sit around a leaflet table on a sage rug by the glass wall, and this morning's delivery trolley has been left parked across the lift doors.**

The player's path matches the challenges from left to right: out of the lift, past the register board (C1), to the counter (C2 and C4), then the chairs (C3). Tokens are handed out from a supply table in front of the counter, and each variable has its own empty tray: guests at the register, badges and visitors on either side of the counter display.

## Challenge walkthrough

Each step of the floor-1 challenges, as the player does it, and the physical spot it uses. Every drop tray starts empty, and all tokens start on the supply table, so no challenge looks solved before the player acts. This is interior layout only; the puzzle code that moves tokens and sets the counter is not part of this spec.

| Challenge | Step | Object or spot | World position | Starting state |
| --- | --- | --- | --- | --- |
| all | pick up a token | `TokenSupply/TokenTable`: three guest figures standing in a column on the left, three ID badges lying side by side in the middle, three visitor stickers in a column on the right | table centre (0, 0, 0), top at y 0.45; guests at x -0.53, badges at x -0.23, 0, 0.23, stickers at x 0.53 | 3 guests, 3 badges, 3 visitor stickers |
| C1 `guests = 0` | "the guide points to the register board" | `Register/DisplayBoard` "VISITOR REGISTER" | (-3.8, 0, -2.0) | - |
| C1 | "place zero guest tokens there" | `Register/GuestTray`, a paper tray marked "G" on the register's side table, right beside the board | (-5.15, 0.6, -2.0) | empty, showing its "G", which is already the right answer: nothing is put in it |
| C1-C4 | "check the counter", "compare the displayed count" | `Reception/NumericCounter` on the centre line, facing the camera | (0, 1.32, -1.63) | shows "0" |
| C2 `badges = 2` | "place two badge tokens by the counter" | `Reception/BadgeTray`, a paper tray marked "B" on the counter ledge, left of the display; the two badges lie side by side inside (see "Drop positions") | (-0.75, 1.34, -1.63) | empty, showing its "B" |
| C3 `chairs = 4` | "count four visitor chairs" | `Seating/VisitorChair1`-`4`, one row on the rug | x 4.85; z -1.35, -0.45, 0.45, 1.35 | 4 chairs; nothing else looks like a visitor chair |
| C4 `visitors = 1` | "place one visitor token" | `Reception/VisitorTray`, a paper tray marked "V" on the counter ledge, right of the display (recommended; see Decisions); the sticker lies flat, centred | (0.75, 1.34, -1.63) | empty, showing its "V" |

The preview camera is fixed and the counter display faces it (+Z), so the display reads the same after every step, whether the player is at the register, the counter or the chairs. The supply table, the three trays and the display are all in view together in the camera render.

**Accent colour:** sage green #789278 (the theme's `theme_trim`). It appears three times: the waiting rug's field, the floor lamp's shade (both on the right) and the register side table's top (on the left).

## Sources

| Guide | What it asks for |
| --- | --- |
| `floor-asset-guide.md`, floor 1 row | ENV-01 (shell modules), ENV-02 (standard office door and frame), FUR-01 (desk and counter), FUR-02 (visitor and office chairs), PRP-01 (tokens), UI-01 (board), UI-02 (counter display). Material variant: warm desk and chair finishes. The register is a shared board with a Godot label. OBS-02 trolley by the entrance |
| `floor-challenge-guide.md`, Floor 1 | Objective: open the visitor register and welcome the first guests. Props: guest tokens, register board, reception counter. Obstacle: a delivery trolley blocks the main entrance; the player enters through the marked side door |
| C1 Guided `guests = 0` | the guide points to the register board; zero guest tokens are placed there; check the counter |
| C2 Act `badges = 2` | two badge tokens are placed by the counter |
| C3 Act `chairs = 4` | count four visitor chairs, so there are exactly four `VisitorChair`s and no decor that looks like a chair |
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
| Main entrance | elevator in the left wall, opening z 0.1 to 1.7 at x -6.8 (doors y 0 to 2.15, threshold x -7.15 to -6.81). Call plate on the wall at z 1.95 to 2.15, y 1.02 to 1.38 |
| Left wall gaps | **both are windows, not doors.** Rear gap z -1.3 to -0.5 (`LeftRear_Segment00` ends at -1.3, `Segment01` starts at -0.5): a solid `WindowBase00` from y 0 to 1.10, sill at 1.06 to 1.14, a hinged casement sash y 1.14 to 5.04. Front gap z 2.8 to 3.6: base to y 1.10, glass y 1.10 to 6.40 |
| Right wall | a framed glass wall z -3.85 to 3.45 on a 1.0 m base (sill y 1.00 to 1.08); solid end segments z -5.2 to -3.85 and 3.45 to 4.25 |
| Back wall | 4 high windows (glass y 5.70 to 7.00) at x -6.2 to -5.0, -4.6 to -3.4, 3.4 to 4.6, 5.0 to 6.2; pilasters at x -6.75, -3.1, 3.1, 6.75 |
| Side door | **none.** Apart from the elevator, every wall gap is a window. No ENV-02 door model exists in the repository |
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
| `guest_token` | 0.10 × 0.175 × 0.122 | 0.15 × 0.26 × 0.18 | standing figure on a round base; z -0.076 to 0.046 (the lean puts the head toward -Z) |
| `badge_token` | 0.13 × 0.02 × 0.20 | 0.195 × 0.03 × 0.30 | flat ID card, clip toward -Z; height is at the clip |
| `visitor_token` | 0.149 × 0.0064 × 0.149 | 0.22 × 0.01 × 0.22 | flat speech bubble (revision 6): x -0.0788 to 0.070, z -0.070 to 0.0788 (the tail reaches toward -X and +Z); cream top at y 0.006; brass band z -0.0625 to -0.0396 (top y 0.0063), `brass_dark` edge to z -0.0364; cream field z -0.036 to 0.066 (bubble radius about 0.0645); label anchor (0, 0.008, 0.010) |
| `office_trolley` | 0.56 × 0.94 × 1.00 | 0.84 × 1.41 × 1.50 | handle on -Z |
| `paper_tray` | 0.33 × 0.08 × 0.27 | 0.50 × 0.12 × 0.40 | contents anchor y 0.02 |
| `paper_stack` | 0.23 × 0.05 × 0.19 | 0.35 × 0.08 × 0.29 | |
| `cardboard_box` | 0.48 × 0.36 × 0.38 | 0.72 × 0.54 × 0.57 | yellow tape (`paper_highlight` #f5c842) |

## Top-down plan

One character is 0.25 m. x runs from -7.15 (left) to 7.15 (right), and each row's z is printed on the right. Back wall at the top, camera side at the bottom. `:` outlines the four zones.

```text
####################FFFFFFFFFFFFFFFFFF####################  z -5.25
#vppp   ppp   ppppp                    ppp      pppppppp #  z -5.00
#vppp   ppp   ppppp                    ppp      pppppppp #  z -4.75
#vppp   ppp   ppppp                    ppp      pppppppp #  z -4.50
#vppp   ppp   ppppp                             pppppppp #  z -4.25
#v                     ::::::::::::                 pppp g  z -4.00
#v                     :   ssss   :                 pppp g  z -3.75
#v                     :   ssss   :                 pppp g  z -3.50
#v                     :   ssss   :                 pppp g  z -3.25
#v                     :  [3]     :                 pppp g  z -3.00
#     :::::::::::::    :          :                 pppp g  z -2.75
#     :  BBBBBBBB :    :DDDDDDDDD :                 pppp g  z -2.50
#     :rrBBBBBBBB :    :DDDDDDDDD :    :::::::::::: pppp g  z -2.25
#     :rrBBBBBBBB :    :bbbnnnuuu :    :~~~~~~~~~~~ pppp g  z -2.00
#     :[2]BBBBBBB :    :bbbnnnuuu :    :~~~~~~VVVV~ pppp g  z -1.75
w     :::::::::::::    :bbbnnnuuu :    :~~~~~~VVVV~ pppp g  z -1.50
w                      :          :    :~~~~~~VVVV~ pppp g  z -1.25
w                      :          :    :~~~~~~~~~~~ pppp g  z -1.00
w                      :          :    :~LLLL~VVVV~ pppp g  z -0.75
#pp                    : KKKKKKK  :    :~LLLL~VVVV~ pppp g  z -0.50
#pp::::::::::          : KKKKKKK  :    :~LLLL~VVVV~ppppp g  z -0.25
E:          :          : KKKKKKK  :    :~LLLL~VVVV~ppppp g  z +0.00
E:   [1]    :          : KKKKKKK  :    :~LLLL~VVVV~ppppp g  z +0.25
E:          :          ::::::::::::    :~LLLL~VVVV~ppppp g  z +0.50
E:          :                          :~~~~~~~~~~~ppppp g  z +0.75
E:TTTTTTxxxx:                          :~~~~~~VVVV~ppppp g  z +1.00
E:TTTTTTxxxx:                          :~~~~~~VVVV~ppppp g  z +1.25
E:TTTTTTxxxx:                          :~~~~~~VVVV~ppppp g  z +1.50
#:TTTTTT    :                          :~~~~~~~~~~~ppppp g  z +1.75
#::::::::::::                          :  [4]  ** :ppppp g  z +2.00
#                                      :       ** :ppppp g  z +2.25
#pppp                                  :       ** :ppppp g  z +2.50
wpppp                                  ::::::::::::ppppp g  z +2.75
wpppp                                              ppppp g  z +3.00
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
| `[1]`-`[4]` | zones: 1 Arrival, 2 Register, 3 Reception, 4 Waiting |
| `T` `x` | delivery trolley (OBS-02); delivery box with its note, on the room side of the trolley |
| `B` `r` | register board (UI-01); sage side table with the empty guest tray (C1) |
| `D` `n` `b` `u` `s` | reception desk (FUR-01); counter display (UI-02) on the ledge; the empty badge tray (C2) and visitor tray (C4) on the ledge on either side of it; staff office chair |
| `K` | token supply table: guest figures, ID badges and visitor stickers (PRP-01) |
| `~` `V` `L` `*` | sage rug; four visitor chairs (FUR-02); low table with two leaflet stacks; floor lamp |

## Zones

| Zone | Job | Anchor | Contents | Footprint |
| --- | --- | --- | --- | --- |
| 1 Arrival | where the player steps out of the lift; holds the obstacle | the elevator (wall feature) | delivery trolley parked across the front half of the doors, a delivery box set down at its room end with a note on top | x -6.7 to -4.1, z -0.2 to 2.0 |
| 2 Register | C1: the visitor register the guide points to first | `DisplayBoard` "VISITOR REGISTER" | board, sage side table on its outer side holding the empty guest tray | x -5.6 to -2.6, z -2.6 to -1.35 |
| 3 Reception | the focal point: the counter display shows every challenge's value; tokens are handed out here (supply) and dropped here (C2, C4) | `OfficeDesk` on the room's centre line, under the floor board | desk, staff chair behind, counter display flanked by the empty "B" and "V" trays, and the token supply table in front on the same centre line | x -1.35 to 1.35, z -4.0 to 0.6 |
| 4 Waiting | C3: four visitor chairs to count | the sage rug | rug, four visitor chairs in one row facing the room, low table with two leaflet stacks, floor lamp at the front end | x 2.75 to 5.5, z -2.2 to 2.75 |

Zones are at least 1.3 m apart (Register to Reception 1.79 m, Reception to Waiting 1.8 m, Arrival to Register 2.7 m, from the trolley at z 1.03 to the board front at z -1.67).

## Layout

Every group is scaled 1.5 (`Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, x, y, z)`). Group positions are world positions. Child positions and turns are local to the group (multiply positions by 1.5 for world offsets). "World" gives the resulting centre. Turns are about +Y, counter-clockwise seen from above: 90° turns a piece's +Z front toward +X, and -90° turns it toward -X.

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local position | World centre | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Reception` (0, 0, -2.0) | `OfficeDesk` | `office_desk.tscn` | FUR-01 | reception counter, focal point (C2) | (0, 0, 0) | (0, 0, -2.0) | 0° | counter ledge on +Z | yes |
| | `OfficeChair` | `office_chair.tscn` | FUR-02 | staff seat behind the counter | (0, 0, -0.9) | (0, 0, -3.35) | 0° | +Z | yes |
| | `NumericCounter` | `numeric_counter.tscn` | UI-02 | shows the variable's value | (0, 0.8825, 0.25), the desk's counter anchor | (0, 1.32, -1.63) | 0° | +Z | no |
| | `BadgeTray` | `paper_tray.tscn` | drop spot (PRP-02 tray model; see Decisions) | C2: where the two badge tokens go, "by the counter"; starts empty. Floor-owned child `Label` (a `Label3D`) shows "B" laid flat on the tray floor. Drop positions: see "Drop positions" | (-0.5, 0.8915, 0.25) on the ledge's top surface | (-0.75, 1.34, -1.63); 0.07 m gap to the display, same on both sides | 0° | label edge on +Z | no |
| | `VisitorTray` | `paper_tray.tscn` | drop spot (PRP-02 tray model; see Decisions) | C4: where the one visitor token goes; starts empty. Child `Label` shows "V" laid flat on the tray floor | (0.5, 0.8915, 0.25) | (0.75, 1.34, -1.63) | 0° | label edge on +Z | no |
| `Register` (-3.8, 0, -2.0) | `DisplayBoard` | `display_board.tscn`, Editable Children on | UI-01 | C1 register board; `Text` reads "VISITOR\nREGISTER"; only the text is overridden (the earlier `Text` transform override was removed on purpose) | (0, 0, 0) | (-3.8, 0, -2.0) | 0° | +Z | yes |
| | `SideTable` | `side_table.tscn` (new model) | decor | sign-in table beside the board; accent 3 | (-0.9, 0, 0) | (-5.15, 0, -2.0) | 0° | - | yes |
| | `GuestTray` | `paper_tray.tscn` | drop spot (PRP-02 tray model; see Decisions) | C1: the spot "there" at the register board for guest tokens; starts and stays empty (C1 places zero). Child `Label` shows "G" laid flat on the tray floor. Replaces the old `SignInSheets` | (-0.9, 0.4, 0) on the side table's top anchor | (-5.15, 0.6, -2.0) | 0° | label edge on +Z | no |
| `Seating` (4.25, 0, 0) | `Rug` | `rug.tscn` (new model) | decor | waiting-zone anchor; accent 1 | (0, 0, 0) | (4.25, 0, 0), top at y 0.037, above the tiles (y 0.008); covers x 2.9 to 5.6, z -2.03 to 2.03 | 90° (long side along z) | - | no |
| | `VisitorChair1`-`4` | `visitor_chair.tscn` | FUR-02 | C3 counts these | (0.4, 0, -0.9), (0.4, 0, -0.3), (0.4, 0, 0.3), (0.4, 0, 0.9) | x 4.85; z -1.35, -0.45, 0.45, 1.35 | -90° | -X, toward the low table and the room (backs to the glass wall) | yes |
| | `LowTable` | `low_table.tscn` (new model) | decor | leaflet table in front of the chairs | (-0.4, 0, 0) | (3.65, 0, 0); x 3.28 to 4.03, z -0.68 to 0.68 | 90° | - | yes |
| | `LeafletStack1`, `LeafletStack2` | `paper_stack.tscn` (new scene) | decor | guest leaflets on the table | (-0.4, 0.3, -0.25), (-0.4, 0.3, 0.25) on the table top | (3.65, 0.45, -0.38), (3.65, 0.45, 0.38) | 0° | - | no |
| | `FloorLamp` | `floor_lamp.tscn` (new model) | decor | marks the front end of the row; accent 2 | (0.4, 0, 1.6) | (4.85, 0, 2.4) | 0° | - | yes |
| `Obstacle` (-5.9, 0, 1.45) | `OfficeTrolley` | `office_trolley.tscn` | OBS-02 | delivery trolley across the front half of the elevator doors | (0, 0, 0) | (-5.9, 0, 1.45); x -6.68 to -5.18, z 1.03 to 1.87 | 90° | handle on -X, toward the lift it was pushed out of | yes |
| | `DeliveryBox` | `cardboard_box.tscn` (new scene) | decor | the delivery, set down at the trolley's room end | (0.8, 0, 0) | (-4.7, 0, 1.45); x -5.06 to -4.34, z 1.17 to 1.74 | 0° | label on +Z | yes |
| | `DeliveryNote` | `paper_stack.tscn` (new scene) | decor | delivery note on the box | (0.8, 0.35, 0) on the box top | (-4.7, 0.52, 1.45) | 0° | - | no |
| `TokenSupply` (0, 0, 0) | `TokenTable` | `low_table.tscn` | decor | the token supply on the centre line in front of the counter, where every token starts | (0, 0, 0) | (0, 0, 0); x -0.69 to 0.69, z -0.39 to 0.39, top y 0.45 | 0° (long side along x) | - | yes |
| | `GuestToken1`-`3` | `guest_token.tscn` (new model and scene, revision 5) | PRP-01 | guest figures (C1 places none, but they show that guests exist) | (-0.35, 0.3, -0.18), (-0.35, 0.3, 0), (-0.35, 0.3, 0.18) on the table top | x -0.53; z -0.27, 0, 0.27; y 0.45 | 0°; the model's figure already leans back 30° on its base | +Z and up | no |
| | `BadgeToken1`-`3` | `badge_token.tscn` (new model and scene, revision 5) | PRP-01 | ID badges (C2 uses two); no letter | (-0.15, 0.3, 0), (0, 0.3, 0), (0.15, 0.3, 0), lying flat in a row | x -0.23, 0, 0.23; z 0; y 0.45 | 0°; the model lies face-up with its clip toward -Z | up, toward the camera | no |
| | `VisitorToken1`-`3` | `visitor_token.tscn` (speech bubble, revision 6) | PRP-01 | visitor stickers (C4 uses one) | (0.355, 0.3, -0.16), (0.355, 0.3, 0), (0.355, 0.3, 0.16), lying flat | x 0.53 (0.5325); z -0.24, 0, 0.24; y 0.45 | 0°; band toward -Z, tail toward -X and +Z | up | no |

ENV-01 comes from the room shell. ENV-02 (door) is not placed: there is no door model and no doorway (see Decisions).

Counted props: exactly 4 `VisitorChair`s. Tokens: 9 (3 guests, 3 badges, 3 visitor stickers), all on the supply table at the start, none on a drop tray. No decor piece is a chair, stool, bench, figure, badge or sticker, and the only paper trays in the room are the three drop spots.

**Token supply.** Three of each kind gives the player a real choice at every step: place zero of three guests, two of three badges, one of three visitors. They are grouped by kind in the same left-to-right order as the room (guests, the register's variable, on the left; visitors on the right): a column of guest figures, three badges side by side, and a column of visitor stickers. The guest figures are 0.27 m apart in the room, so each head shows above the figure in front. The stickers have 0.02 m (native) between them, and every group has at least 0.06 m to the next.

**Token designs (revision 5).** Each kind is its own model, so it reads as what it is without a letter. Each has its own shape and its own accent colour from the palette. The shapes alone tell the kinds apart, so the colours are a second cue, not the only one (colour-blind safe). None of the three uses `number_token`.

| Kind | Variable | Model | Shape (what makes it read as that thing) | Accent | Rests |
| --- | --- | --- | --- | --- | --- |
| Guest | `guests` (C1) | `guest_token` | a small paper-doll figure: round cream face, dark green coat with a cream collar, on a round wooden base. A guest is a person, and the figure matches the game's paper-doll characters. It is the only **standing, upright** kind | `board_green` #3f5b4a, the same green as the register board where guests are counted | standing; the figure leans back 30° on its base so it faces the camera |
| Badge | `badges` (C2) | `badge_token` | an ID card: cream **rectangle** with a brass clip, a teal header band, a photo square and name lines | `cloth_teal_deep` #2f716b, a deeper step of the "information" teal of the reception staff chair | flat, face up |
| Visitor | `visitors` (C4) | `visitor_token` | a speech-bubble "HI" sticker (revision 6): a flat cream **bubble with a chunky tail** at its lower left, an ink hull all round, and one gold band over the top fifth. The bubble and tail are the silhouette; the word "HI" fills the cream field as one big glyph pair, so it reads as a greeting sticker, not a coin, coaster or fruit slice. "HI" is a fixed flat `Label3D` named `Hello` in the scene: Fredoka, ink #5a3217, `outline_size` 0, `font_size` 64, `pixel_size` 0.00165 (ink 0.084 m wide, 0.078 m tall native), at token-local (0, 0.008, 0.0025), turned -90° about X | `brass` #c9a24a gold, matching the counter display's brass trim, where visitors are counted | flat, face up |

How they tell apart at a glance:

- **Silhouette:** an upright person, a flat rectangle with a clip, a flat circle.
- **Value:** a dark figure, a cream card with a mid-tone band, and a cream disc with a light band.
- **Hue:** green, teal, gold.

In the mock-up the figure is the strongest read. The badge and sticker are told apart by corners against roundness and by the clip, even in the full camera view where each is under 15 px. The three kinds carry no letter; the G / B / V letters stay on the trays.

**Tray labels.** Each drop tray gets a letter matching its tokens: "G" on `Register/GuestTray`, "B" on `Reception/BadgeTray`, "V" on `Reception/VisitorTray`. Each is a `Label3D` named `Label`, added as a child of the tray instance in the floor scene, not in the shared `paper_tray.tscn`, because other floors use the tray without letters.

| Property | Value |
| --- | --- |
| Transform (tray-local) | position (0, 0.022, 0), on the tray floor just above its contents anchor (y 0.02); rotation -90° about X, so the letter lies face-up with its top toward -Z (the back wall) and reads upright from the camera |
| Text | "G", "B" or "V" |
| Font and colour | Fredoka, `modulate` #5a3217 ink, `outline_size` 0 (the settings the old lettered `number_token`s used) |
| Size | `font_size` 64, `pixel_size` 0.0022: about 0.1 m tall native (0.15 m in the room) on the tray floor's 0.24 m depth |

The letter lies flat instead of on the tray's +Z front edge. The edge is only 0.083 m tall native, so a letter there would be at most 0.06 m tall, about 3 px from the camera and seen almost edge-on. Lying flat, the camera sees it at about 30° off-axis, so the 0.1 m glyph keeps its full size. Dropped tokens cover part of the tray letter and identify themselves by their shape, so the spot stays identified when filled. Checked in the zoomed renders, both empty and filled.

**Drop positions.** These are where placed tokens rest, for future puzzle logic. They are tray-local (the trays have no scale of their own; Reception and Register are scale 1.5). Guest figures stand on their base, and badges and stickers lie flat, all at 0°.

| Challenge | Tray | Tokens | Tray-local position(s) | World position(s) |
| --- | --- | --- | --- | --- |
| C1 `guests = 0` | `Register/GuestTray` | none; the tray stays empty and shows its "G". It holds up to 3 guest figures side by side if a later challenge needs them | (-0.1, 0.02, 0.02), (0, 0.02, 0.02), (0.1, 0.02, 0.02); the first spot used is the centre | (-5.30, 0.63, -1.97), (-5.15, 0.63, -1.97), (-5.00, 0.63, -1.97) |
| C2 `badges = 2` | `Reception/BadgeTray` | 2 badges, flat, side by side | (-0.075, 0.02, 0) and (0.075, 0.02, 0) | (-0.86, 1.37, -1.63) and (-0.64, 1.37, -1.63) |
| C4 `visitors = 1` | `Reception/VisitorTray` | 1 sticker, flat, centred | (0, 0.02, 0) | (0.75, 1.37, -1.63) |

Fit:

- **Badges:** each is 0.13 m wide native, so two side by side with a 0.02 m gap take 0.28 m of the tray's 0.333 m width. They are 0.20 m long including the clip, inside the tray's 0.267 m depth.
- **Guest figures:** the bases are 0.092 m round at 0.1 m centres, so three fit across the tray (outer edges at x ±0.146). They sit 0.02 m forward so the 30° lean stays over the tray.
- **Visitor sticker:** the speech bubble's bounds are 0.149 × 0.149 m, centred in the tray (0.333 × 0.267).

Placed tokens cover the tray's letter, which is fine: the tokens identify themselves. All three filled trays were checked in the zoomed renders.

The rug lies at y 0; its top (0.037) is above the floor tiles (y 0.008), so it shows. The pieces on it (the four visitor chairs and the low table) stay at y 0, like all other furniture, and are not raised to the rug's top. Their feet sit under the rug surface, which reads as pile from the camera's distance of about 21 m. Keeping y 0 also leaves their collision boxes on the floor and lets the rug move or go without re-heighting anything. The floor lamp stands off the rug, also at y 0.

## Routes and sight lines

| Check | Result |
| --- | --- |
| Elevator opening | z 0.1 to 1.03 is clear (0.93 m, at least the 0.9 m R5 asks for); the trolley fills z 1.03 to 1.87. Behind the opening, the clear band widens to z -0.12 to 1.03 (1.15 m) between the left snake planter and the trolley, then to the whole open floor past x -5.18. The delivery box (z 1.17 to 1.74) sits beyond the trolley's room end and stays out of this band |
| Elevator to Register | open floor; board front at z -1.67, more than 1.6 m from the trolley |
| Elevator to Reception | open floor; desk front at z -1.39 |
| Supply table to counter | 0.99 m clear between the table's back edge (z -0.39) and the desk front (z -1.39), so the player stands between them to take a token and drop it on the ledge. 2.21 m from the table's right edge (x 0.69) to the rug, 3.65 m from its left edge to the delivery box |
| Supply table to register and chairs | open floor all round: the table is the room's only piece between z -1.39 and z 1.03 near the centre line, and the elevator-to-rug route passes in front of it (z 0.39 to 4.45) |
| Elevator to Waiting | open floor to the rug; low table front edge at x 3.28 |
| Behind the counter | 1.79 m between the board (x -2.89) and the desk (x -1.09); 1.81 m between the desk (x 1.09) and the rug (x 2.9); staff chair back at z -3.77, 0.28 m clear of the back planters' line (z -4.05) and 1.18 m from the wainscot |
| Leg room | staff chair front (z -2.99) to desk back (z -2.50): 0.49 m. Visitor chair fronts (x 4.51) to low table (x 4.03): 0.48 m |
| Gaps between pieces | board to side table 0.14 m (a pair), chair to chair 0.18 m, chair backs to the right planters at least 0.39 m, lamp to the front chair 0.47 m and to the angled planter 0.6 m, trolley to delivery box 0.12 m |
| Rug | extends 0.34 m past the chair backs, 0.38 m past the low table and 0.32 m past the end chairs; floor lamp stands just off it (0.15 m) |
| Focal point | the desk is on the centre line x = 0 under the floor board, between the matching back pilasters, sconces and planters at x ±3.1. Nothing stands between it and the camera |
| Back-wall decor | board top 2.80 m at z -2.0: the camera's sight line to the department banner passes about 5.7 m up there, and the line to the floor board's bottom edge passes about 5.2 m up over the desk. The floor board, banner, clock and emblem stay fully visible (checked in the mock-up render) |
| Labels | register board, counter display, trays and tokens all face the camera: the guest figures lean 30° back toward it, the badges and stickers lie face-up, and the tray letters lie flat on the tray floors. The badge and visitor trays sit on the ledge with nothing in front of them, 0.07 m from each side of the display. Their "B" and "V" read clearly in the zoomed counter render, empty and filled, and the display's "0" is unobstructed. The guest tray's "G" reads in the zoomed register render, and three guest figures fit in it (design5b). The supply shows a column of guest figures, three ID badges and a column of round stickers; each kind reads by its silhouette (design5b zoomed and camera renders). With the staff-side forms removed, nothing touches the visitor tray's top edge |
| Supply table and the counter | the table and its tokens reach about 0.65 m. The camera's sight line to the ledge passes about 3.8 m up at z 0, so the supply hides nothing of the counter, trays or display |
| Palm fronds | the front-left palm's fronds (from y 1.84) cover the floor near the left wall from about z 1.35 to 3 in the camera view. Nothing sits there except the trolley's handle end. The delivery box and its note stand at x -5.06 to -4.34, outside the fronds (x -6.84 to -5.18) |
| Counting | the four chairs form one evenly spaced row on a plain rug, seen from the side with their seats showing (backrests are on the far side). The lamp's shade hides nothing of the front chair (its sight-line shadow ends at z 1.75; the chair ends at z 1.71) |
| Planters and walls | no piece overlaps a planter, the living wall, a window base or the elevator. Every collision box stays inside x -6.7 to 6.7, z -4.95 to 4.45 (closest: trolley x -6.68) |

## Finishes

| Piece | Finish |
| --- | --- |
| Existing props | keep their own materials: `wood_warm` #a86e3c, `wood_ink_trim`, `kraft_body`, brass, `cloth_terracotta` visitor seats, `cloth_teal` staff seat, `board_green` register. These are the guide's "warm desk and chair finishes", so no material overrides |
| New decor | the accent sage #789278 (same value as the theme's `theme_trim`) on the rug field, the lamp shade and the side-table top; everything else from the existing palette (`wood_warm`, `wood_ink_trim`, `brass`, `brass_dark`, `paper_warm` #f4ecd8, `ink_outline` #5a3217) |
| Accent meanings | the delivery box's yellow tape (#f5c842) sits by the obstacle, which fits yellow's attention meaning. Red appears nowhere; teal stays on the staff chair and the trolley's cloth |

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones with one job each (arrival, register, reception, waiting), each anchored by the elevator, the board, the desk or the rug, with at least 1.3 m of clear floor between them | 5 |
| R2 Focal point | the reception desk and its counter display sit on the centre line directly under the floor board, framed by the shell's matching pilasters, sconces and planters at x ±3.1; nothing tall is between it and the camera | 5 |
| R3 Alignment | every turn is 0°, 90° or -90°, including the trolley. The desk, board and side table share the z -2.0 centre line. The chairs form one row 0.9 m apart, centred on the rug and the low table. Group origins sit on the 0.05 m grid | 5 |
| R4 Groupings | seating: rug, low table, lamp at the end. Desk: staff chair, counter display between its two lettered trays; the supply table sits in front on the same axis. Board: side table with the guest tray beside it. Trolley: delivery box beside it | 5 |
| R5 Clearance | walkways at least 0.93 m (the elevator opening is the narrowest); groups 1.3 m or more apart; leg room 0.48-0.49 m. The delivery box stands 0.12 m from the trolley's end, as a pair, and out of every walkway | 4 |
| R6 Balance | the tall pieces sit on a diagonal: the 2.8 m register board at the back left and the 2.1 m lamp at the front right, with the shell's fig (back right) and palm (front left) completing the cross. The low wide lounge on the right balances the board, side table and trolley on the left. The low supply table on the centre line fills the middle of the room without adding height, and the front stays open play floor | 4 |
| R7 Restraint | small decor: Arrival 2 (box, note), Register 1 (side table; its tray is a drop spot), Reception 1 (supply table; the staff-side forms were removed because they touched the visitor tray in the camera view), Waiting 3 (two leaflet stacks, lamp). No extra chairs. The 9 tokens are puzzle props gathered on one table, not loose decor, and no tray holds anything at the start. About 80% of the usable floor (126 m²) stays clear | 5 |
| R8 Palette | warm wood, kraft, cream paper, brass and cloth only; sage #789278 repeats three times across the room | 4 |
| R9 Storytelling | the room reads as a lounge ready for guests: register out with an empty guest tray, counter staffed with empty trays either side of its display, guest, badge and visitor tokens laid out on a welcome table, chairs around a table of leaflets. The trolley is plausibly abandoned where it came out of the lift, beside its delivery | 4 |
| R10 Readability | register label, counter display, the three lettered trays (G, B, V) and the nine tokens face the camera and are unobstructed. Each token kind reads as what it is by silhouette alone: an upright paper-doll guest, a flat ID card with a clip, a flat speech bubble with a tail, printed "HI" across its cream field (fixed `Hello` label, 0.084 m wide native, 0.13 m in the room), so it reads as a greeting sticker, not a round label. The colours (green, teal, gold) are a second cue, not the only one. Every challenge spot is in the one camera view, and the trays are told apart by their letters, not only by their position. The delivery box and note sit outside the palm fronds. Floor board, banner, clock and emblem stay visible (checked in the mock-up renders) | 5 |

## Missing

### Models (environment-artist)

Build each at the furniture kit's **native** scale (the desk is 0.9 m tall), so it matches the other objects and floor 1's 1.5 group scale. Origin at the centre of the base on the floor (y 0), front on +Z, long side along X. Low-poly storybook shapes with chunky bevels and the dark ink outline, matte. No lights in the models.

| Model | Purpose | Native size (placed at 1.5) | Materials | Silhouette | Anchors and collision |
| --- | --- | --- | --- | --- | --- |
| `rug.glb` | anchors a seating or reception zone (kit piece, reusable on floors 2 and 29) | 2.7 × 1.8 m, 0.02 m thick (4.05 × 2.7 × 0.03 m) | field `cloth_sage` #789278; a 0.12 m border band in `paper_warm` #f4ecd8; thin `ink_outline` edge | flat rectangle with slightly rounded corners and a slight bevel, no fringe or pattern noise | none; the object scene has no collision |
| `low_table.glb` | leaflet table in the middle of a seating group | 0.9 × 0.3 × 0.5 m (1.35 × 0.45 × 0.75 m) | top `wood_warm` #a86e3c with `wood_ink_trim` #5a3a22 edge; lower shelf `kraft_body` #b98a52 | a thin top slab overhanging four chunky square legs, with an open lower shelf at about 0.08 m. **Must read as a table, not a bench**: no cushion and no solid sides, legs clearly visible | `low_table_top_anchor` at (0, 0.30, 0); one box collision |
| `side_table.glb` | small table beside a board, a desk or the end of a seat row | 0.4 m round × 0.4 m tall (0.6 × 0.6 m) | top `paint_sage_accent` #789278 (a new material: `paint_sage` already exists in `filing_cabinet` and `open_rack` as about #8a9878) with a `wood_ink_trim` rim; turned `wood_warm` pedestal; `wood_ink_trim` round foot | round top on a single pedestal and a round foot. **Must not read as a stool**: the top is wider than the foot and visibly thin | `side_table_top_anchor` at (0, 0.40, 0); one box collision |
| `floor_lamp.glb` | marks a zone's corner or frames a focal point | 1.4 m tall, foot 0.3 m round, shade 0.36 m round (2.1 m tall, 0.54 m shade) | foot `brass_dark` #8a6a2c; pole `brass` #c9a24a, about 0.04 m thick; drum shade `cloth_sage` #789278 outside with a `paper_warm` inside rim | weighted round foot, straight pole, drum shade from y 1.0 to 1.4, tapering from 0.36 m at the bottom to 0.26 m at the top. Light comes from the floor's lighting scene | one box collision around the foot and pole (about 0.3 × 1.4 × 0.3 m) |
| `guest_token.glb` (revision 5, **interactables-artist**: the player places it) | the C1 guest, a placeable token that reads as a person (a guest) at a glance | round base 0.092 × 0.016; figure 0.10 wide × about 0.16 tall × 0.012 thick, leaning back 30°; overall about 0.10 wide × 0.175 tall × 0.10 deep (at 1.5: 0.15 × 0.26 × 0.15 m) | base `wood_warm` #a86e3c with a `wood_ink_trim` #5a3a22 rim; coat `board_green` #3f5b4a with an `ink_outline` #5a3217 edge; face and collar `paper_warm` #f4ecd8; head outline `ink_outline`; optional hair cap `kraft_dark` #8e6438 and two ink dot eyes | **a flat paper-doll figure standing on a round wooden base, facing +Z, its flat body leaning back 30° so the camera sees its face.** Round head (0.084 across with the outline) over rounded shoulders and a body that narrows slightly to the base; a small V-shaped cream collar. Chunky, cut-out, no arms or legs. It must be the only upright token and must not look like a chess pawn or a peg: the big round cream head on a dark body is the read | pivot at bottom centre (0, 0, 0) of the base; `guest_token_label_anchor` on the coat front at about (0, 0.06, 0.01), for optional text later; no collision |
| `badge_token.glb` (revision 5, **interactables-artist**: the player places it) | the C2 badge, a placeable token that reads as an ID or visitor badge at a glance | card 0.13 wide × 0.17 long × 0.012 thick; with the clip, 0.13 × 0.20 overall, 0.02 at the clip (at 1.5: 0.195 × 0.30 m) | card `paper_warm` #f4ecd8 with an `ink_outline` #5a3217 edge; header band `cloth_teal_deep` #2f716b (roughness 0.9), raised to y 0.0114-0.0127, level with the photo; photo square `kraft_body` #b98a52 with a `wood_ink_trim` #5a3a22 head-and-shoulders silhouette; two name lines `wood_ink_trim`; clip `brass` #c9a24a; slot `ink_outline` | **authored lying flat, face up (+Y), clip end toward -Z**, so it reads upright from the camera with no turn. A portrait card with softly rounded corners (about 0.012 radius) and a slight bevel. Teal band across the top 0.035; a dark slot (0.03 × 0.008) in the band; a brass clip (0.036 wide, 0.03 long, 0.018 tall) over the slot and past the card's top edge. Photo square 0.058 centred just below the band, with a simple round head and rounded shoulders. Two name lines (0.08 and 0.056 long, 0.01 thick) below the photo. Chunky but thin: no lanyard, so it stays a flat token and fits two to a tray. It must look nothing like the round `visitor_token` sticker or the standing `guest_token` | pivot at bottom centre (0, 0, 0) of the card's footprint, the card's centre at about (0, 0, 0.015); `badge_token_label_anchor` at (0, 0.013, 0.065) on the name lines, for optional text later; no collision |
| `visitor_token.glb` (revision 6, **interactables-artist**: the player places it; built and reviewed) | the C4 visitor, a placeable token that reads as a "hi, I'm a visitor" greeting sticker | bounds x -0.0788 to 0.070, y 0 to 0.0064, z -0.070 to 0.0788 (at 1.5: about 0.22 × 0.01 × 0.22 m) | body `paper_warm` #f4ecd8 with an `ink_outline` #5a3217 hull all round; band `brass` #c9a24a with a `brass_dark` #8a6a2c edge | **authored lying flat, face up (+Y), band toward -Z**, so it reads upright from the camera with no turn. A round speech bubble (radius about 0.0645 inside the hull) with a chunky tail at the lower left, toward -X and +Z, its tip 0.102 from the centre. One brass band over the top 20 % (z -0.0625 to -0.0396) with a `brass_dark` edge to z -0.0364. No bottom strip, no name line, no peel lip: the cream field (z -0.036 to 0.066) is left clear for the scene's "HI". No text modelled. It must not look like a badge (no corners, no clip) | pivot at bottom centre (0, 0, 0); `visitor_token_label_anchor` at (0, 0.008, 0.010), the centre of the cream field; no collision |

### Object scenes (set-dresser)

| Scene | From | Collision |
| --- | --- | --- |
| `rug.tscn`, `low_table.tscn`, `side_table.tscn`, `floor_lamp.tscn` | the new models above | rug none; the others one `BoxShape3D` each |
| `paper_stack.tscn`, `paper_tray.tscn` | existing GLBs | none: they sit on furniture, like `numeric_counter` (a box here would overlap the desk's and fail the props test) |
| `cardboard_box.tscn` | existing GLB | one `BoxShape3D` |
| `guest_token.tscn`, `badge_token.tscn`, `visitor_token.tscn` (revision 5) | `guest_token.glb`, `badge_token.glb`, `visitor_token.glb` | none: they sit on furniture or in a tray, like `numeric_counter`. Three separate scenes, one per kind. `guest_token.tscn` and `badge_token.tscn` have children `Model` and an empty `Text` (`Label3D`, Fredoka, ink, `outline_size` 0) at the model's label anchor: on the badge laid flat (-90° about X) like the tray letters, on the guest figure tilted with the coat (-30° about X). Later logic can write a name or number; floor 1 leaves both empty. `visitor_token.tscn` (revision 6) has `Model` and one label only, a fixed `Label3D` named `Hello`: text "HI", Fredoka, `modulate` #5a3217, `outline_size` 0, `font_size` 64, `pixel_size` 0.00165, horizontal and vertical alignment centre, position (0, 0.008, 0.0025), rotation -90° about X (face up, top of the word toward -Z), `double_sided` off. Its empty `Text` is deleted, so nothing sits on top of "HI". Glyph extents: at size 64 the ink runs 51 px wide (H 4 to 41, I 48 to 55 of a 58 px advance) and 47 px tall, so 0.084 × 0.078 m native, spanning x -0.041 to 0.043 and z -0.033 to 0.045. Clearances: 0.0034 below the band's dark edge (z -0.0364), and at the lowest row (z 0.045) the bubble is 0.047 wide each side of the centre, 0.0037 past the right corner of the "I" (the tail adds room on the left). It sits 0.002 above the cream top (y 0.006), so it does not z-fight. It is 0.0075 toward -Z from the label anchor: centred on the anchor, the corners would cross the round edge unless the word shrank to about 0.075 m. A 0.09 m word does not fit with 0.003 clearance: the field is round, so the bottom corners would cross the hull |

Name every decor node uniquely (as in Layout), because the props test keys collision boxes by node name.

Revisions 3 and 4 need no new models or object scenes: `paper_tray.tscn` and `low_table.tscn` already exist (the revision-3 tokens used `number_token.tscn`, replaced in revision 5). The trays and tokens have no collision; the supply `TokenTable` uses the low table's box. Name the new nodes as in Layout (`GuestTray`, `BadgeTray`, `VisitorTray`, `TokenTable`, `GuestToken1`-`3`, `BadgeToken1`-`3`, `VisitorToken1`-`3`); `TokenTable` must not reuse the name `LowTable`, because the props test keys collision boxes by node name.

Revision 4 adds, in the floor scene only:

- a `Label3D` child named `Label` under each of `Register/GuestTray`, `Reception/BadgeTray` and `Reception/VisitorTray` (settings in "Tray labels" under Layout);
- the removal of `Reception/FormStack`.

Revision 5 needs three new models and scenes: `guest_token`, `badge_token` and `visitor_token` (briefs above). In the floor scene it replaces all nine `number_token` instances under `TokenSupply`: `GuestToken1`-`3` with `guest_token` at local x -0.35, z -0.18 / 0 / 0.18; `BadgeToken1`-`3` with `badge_token` at local x -0.15 / 0 / 0.15, z 0; `VisitorToken1`-`3` with `visitor_token` at local x 0.35, z -0.16 / 0 / 0.16. All at local y 0.3, turned 0°, with no letter in `Text`. Node names stay the same, so nothing else changes. Floor 1 then uses no `number_token`; the scene stays in the kit for the number puzzles on other floors (PRP-01).

Revision 6 changes only the visitor stickers: the built `visitor_token.glb` is now a speech bubble, `visitor_token.tscn` swaps "HELLO" for "HI" and drops its empty `Text` (scene row above), and in the floor scene `VisitorToken1`-`3` move to local x 0.355 (from 0.35). The bubble's tail reaches 0.0788 toward -X, so at x 0.35 the column came within 0.056 m of the badge row (badge edge x 0.215); at 0.355 the gap is 0.061 m, back above the 0.06 minimum. World x stays about 0.53 (0.5325). Nothing else moves.

## Decisions and open questions

| Item | Decision or question |
| --- | --- |
| **Side door (guides vs room)** | The challenge guide says the trolley "blocks the main entrance" and the player "enters through the marked side door". The asset guide lists ENV-02 (door and frame) but only says "OBS-02 trolley by the entrance". The lounge shell has no door: the left-wall gaps at z -1.3 to -0.5 and 2.8 to 3.6 are windows on a 1.1 m solid base, the right wall is glass on a 1.0 m base, the back windows start at 5.7 m and the front is open. No ENV-02 model exists. **This design follows the asset guide**: the trolley narrows the elevator to a 0.93 m opening, so the room can still be entered. **Recommendation:** have the shell owner add an ENV-02 door for floor 1 in the left-rear window bay (z -1.3 to -0.5, widened to about 1.0 m clear; the left snake planter at z -0.48 to -0.12 and the curtain at z -0.54 to 0.02 would need to move). It opens onto the clear arrival floor between the register and the elevator, and it does not affect this layout. Then turn the trolley to 0° to fill the elevator opening. Whether the player then starts outside that door rather than in the lift is a product decision, not a layout one |
| Current saved trolley | In the saved scene the trolley (scale 1.5, 15°) covers z 0.29 to 1.95, which leaves only about 0.2 m of the elevator opening. That effectively blocks the only way in. This layout fixes it (0.93 m clear) |
| Staff office chair (C3 risk) | Kept. A counter needs a seat behind it (R4), and it is clearly different from the visitor chairs: teal, on castors, behind the 1.34 m counter and away from the four terracotta chairs on the rug. C3 says "count four visitor chairs". **Recommendation:** keep it. If playtesting shows players counting 5, remove it rather than changing the visitor chairs |
| Prop scale | The saved scene scales its groups (Register 1.4, the rest 1.5); native props looked doll-sized in the 14.3 × 9.7 m room. This spec uses **1.5 on every group**, so one kit scale applies to the furniture and the new decor. The register board grows from 2.61 to 2.80 m and still clears the emblem and banner. **Recommendation:** keep 1.5. If more floors need it, consider baking it into the object scenes later rather than repeating group scales |
| Token starting state (revision 3) | All 9 tokens start on the supply table; every drop tray starts empty. The earlier B, B, V tokens on the counter ledge are removed, together with the `Props/Reception/Tokens` group, because they made C2 and C4 look solved before the player acted |
| Drop spots | One tray per variable, so the room shows the lesson: each name (`guests`, `badges`, `visitors`) has its own place that holds a value. The guest tray is at the register board because C1 says "place zero guest tokens there"; the board itself has no ledge. The badge tray is on the counter ledge because C2 says "by the counter". The trays reuse the existing `paper_tray` model (PRP-02 in the asset guide, which does not list PRP-02 for floor 1). **Recommendation:** accept PRP-02 as a reused shape here, since no floor-1 asset gives a tray; record it in the floor's asset row if the guide owner agrees |
| **C4 visitor spot (open question)** | The guide does not say where the visitor token goes. **Recommendation:** the `VisitorTray` on the counter ledge, right of the display. It mirrors the badge tray, so the display is framed by its two variables (R2), and the step "explain what the assignment stores and where" has its answer next to the display that shows the value. The register tray stays for guests only, so two variables never share a spot. Alternative: a second tray at the register, since the board reads "VISITOR REGISTER". That would put two different variables at one board, which blurs the one-place-per-variable idea |
| Token count | 3 of each kind. C1 needs zero guest tokens but the player should see that they exist; C2 needs 2 of 3 badges and C4 1 of 3 visitors, so each step is a choice rather than "take everything". The puzzle may stage fewer per challenge; the room shows all three kinds from the start |
| Tray labels (revision 4) | The room-critic found the badge and visitor trays could not be told apart (R10 = 3). Each tray now carries its letter, laid flat on the tray floor (see "Tray labels" under Layout). The brief asked for the +Z front edge, but that edge is only 0.083 m tall native, so a letter there would be about 3 px and seen nearly edge-on. Laid flat, the letter is the same 0.1 m glyph as on the tokens. The labels are floor-scene children of the tray instances, not part of the shared `paper_tray.tscn` |
| PRP-02 for floor 1 (guide gap) | The three drop trays use the `paper_tray` model, which is PRP-02 in `floor-asset-guide.md`. Neither floor 1's row (line 46: ENV-01, ENV-02, FUR-01, FUR-02, PRP-01, UI-01, UI-02) nor PRP-02's own row (line 32: floors 5, 7-8, 14-15, 17, 19, 21, 24, 26, 28, 30) lists floor 1. **Recommendation:** the guide owner adds floor 1 to PRP-02, used as drop trays for the C1, C2 and C4 tokens. The spec does not edit the guide |
| Companion for the supply table | Not added. The table is tied to the reception group by its axis: it stands on the same centre line, 0.99 m in front of the counter. Every existing piece that could join it either repeats the waiting zone (floor lamp, side table) or adds clutter near the tokens (boxes, bins, paper). Revisit only if the critic scores R4 or R6 below 4 |
| Tray liner contrast | Skipped: the letters already separate the trays, and a contrasting liner would be a change to the `paper_tray` model |
| Badge design (revision 5) | The user asked for badges that read as badges. `BadgeToken1`-`3` become a new `badge_token` model: a flat ID card with a clip, teal band, photo and name lines, built by the interactables-artist because the player places it. It is a new model, not a variant of `number_token`, because the token is a round standing disc and a badge needs a different silhouette, not just a different label. The guest and visitor tokens were redesigned afterwards (see "Three token kinds") |
| **Badge letter (open question)** | The badge has no letter. The "B" stays on the badge tray so the three trays keep one G / B / V system. Alternative: a small badge icon on the tray instead of "B". **Recommendation:** keep "B". A Label3D can only draw text, so an icon would mean a tray model or decal change, and two different marking systems would be less consistent than three letters |
| Badge header colour (resolved) | Darkened to `cloth_teal_deep` #2f716b (roughness 0.9), raised to y 0.0114-0.0127, level with the photo: `cloth_teal` #5f8c86 washed out under the golden light. It is still the "information" teal family, so the badge reads as issued by reception. The asset review passed it |
| Three token kinds (revision 5) | The user asked for guest and visitor tokens that read as what they are, like the badge. Guests become a standing paper-doll figure (a person), visitors a flat round "hello" sticker, badges stay the ID card. Three separate scenes, not one scene with variants: each kind has its own model and anchor, there is no switching logic to write, and each is named for what it is. The first guest mock-up (a small terracotta peg) blended with the wood; the dark green coat and big cream head fixed that. `number_token` is no longer used on floor 1 |
| Visitor sticker readability (resolved, revision 6) | The room-critic found the round sticker read only as "a round label", and "HELLO" was about 2 px tall at the fixed overview camera. The user chose a speech-bubble sticker printed "HI": the bubble with its tail is the silhouette, and "HI" is two large glyphs filling the cream field (0.13 m wide in the room). Checked in zoomed and full-camera mock renders with the built model |
| Design note: token readability | At the fixed preview camera (about 21 m away), a token is 15-25 px, so each token must read by its silhouette plus at most one or two large glyphs. Small printed words, name lines and fine detail do not survive; use them only as texture, never as the cue |
| **Guest and badge colours (open question)** | Green #3f5b4a and teal #2f716b are close for some colour-blind players. The shapes carry the difference (upright figure against flat card), and the values differ (dark coat against cream card). **Recommendation:** keep both; the green ties guests to the register board and the teal ties badges to reception. If the critic disagrees, change the coat to `cloth_terracotta` #b5623f, not the badge band |
| **Sticker gold and the yellow "attention" accent (open question)** | Brass #c9a24a is the room's trim metal, not `paper_highlight` #f5c842, so it should not read as "attention". **Recommendation:** keep brass; reject anything close to #f5c842 in the model review |
| **Guest lean (open question)** | The camera looks down at 60°, so a 30° backward lean turns the figure's face almost square to it, and each head shows above the figure in front. Upright, the face would be seen 60° off-axis. **Recommendation:** keep 30°, built into the model so the scenes need no turn |
| **One supply pitch (suggestion, not adopted)** | The guest column is at 0.18 m pitch and the sticker column at 0.16 m (local). One pitch for both columns, for example 0.17 m, would make the supply look more ordered. Not adopted now: both columns fit and read, and the guest pitch keeps each head clear of the figure in front. Revisit if the critic flags R5 |
| **Lighter guest coat (suggestion, not adopted)** | `board_green` #3f5b4a reads almost black under the golden light. One step lighter (toward the sage accent #789278) would show the coat's shape better. Not adopted now: the dark coat gives the strongest contrast with the cream head, which is what makes the figure read. Revisit with the interactables-artist if the critic finds the figure a dark blob |
| **Tray letters** | Kept as G / B / V. Picture icons on the trays would match the new tokens, but a Label3D draws only text, and the letters already read and match the variable names. **Recommendation:** keep the letters |
| Supply table companion | Unchanged by revision 5: the badges sit in the table's middle, so the table reads as a reception hand-out table |
| Reading the counter | The fixed preview camera sees the display face-on after every step, including C3 at the chairs. Seen from the chairs inside the room the display would be about 71° off its axis. This matters only if a future camera follows the player; then a second display near the chairs would be a product decision |
| Box beside the obstacle | One `cardboard_box` (OBS-01 shape) is used as decor at the trolley's room end, as the style guide's decor kit allows. It moved there from the wall corner because the palm fronds hid it and half its note from the camera. Dropping the box was the alternative, but it keeps R4's grouping and R9's story (a delivery being unloaded), and it stays out of the elevator walkway (z 0.10 to 1.03) |
| R2 and accent colour | No layout change for R2: the tokens add contrast at the counter. If the critic still finds the pale rug pulling the eye from the desk, the fix belongs to the model, not the layout. Under golden light, sage #789278 can drift toward khaki. I recommend the environment-artist check the rug and lamp shade in the floor render and, if needed, deepen the rug field one step (for example toward #6b856b) while keeping the lamp shade and side table on #789278 |
| Mock-up | Revision 1 was checked with a scratch mock-up (placeholder shapes for the then-missing models). Revision 3 was checked on the built scene with the changes applied in a scratch script: preview camera, top-down, and zoomed on the counter and on the register. Nothing in the repository was changed |
