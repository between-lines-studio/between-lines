# Floor 4: Supply Counter, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_04_supply_counter.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`), `lighting_dawn.tscn` (`LightingDawn`: rainy dawn, rain in the windows under a lilac-to-rose sky, soft lilac light from the right-rear windows, lavender shadows, bright warm lamps, two faint cool sunbeam shafts that belong to the lighting scene), `PreviewCamera` (keep as is). No `Flicker` on this floor |
| Theme | `features/world/resources/office/themes/floor_04_supply_counter.tres` (walls pale sage plaster #dee0cb, terracotta quarry tiles #8a6856 / #785747, grout #4d382e, trim sage #78965c) |
| Concept | "A stocked supply counter": deliveries come up in the lift, are laid out on an intake table, and are carried to colour-coded supply bins. The stock board and the counter's TOTAL display show each sum. The direct aisle from the lift is blocked by a pallet of boxes |
| Status | Approved and built. Fix round 1 after the room-critic (3.6): a front-right floor lamp and a low right-middle side table for R6; file folders in zones 2 and 3 for R7; both rack boxes on one shelf; raised flat captions on the seven bins; placement changes for the side table, stock bin, stock lamp, filing cabinet and back-right planter |
| Test | `features/world/tests/unit/objects/test_floor_04_props.gd` (to be written by the set-dresser, like floors 1 and 2) |

## Story

A stocked supply counter where deliveries from the lift are carried from the intake table into labelled, colour-coded bins, and the stock board or the counter's TOTAL display shows each sum.

**Accent colour:** sage #78965c, the theme's `theme_trim`. The kit's `cloth_sage` #789278 and `paint_sage` #8a9a78 already match it, so no override is needed. It appears three times: the customer rug in front of the counter, the open rack under the emblem, and the filing cabinet on the right wall. Sage is green, which means success, so it suits stock that has arrived and been counted.

The seven bin colours are a material variant that the guide requires, and they are not accents. They are muted, keep away from signal red, green and teal, and each bin also carries a letter, so colour is never the only cue (see Finishes).

## Challenge walkthrough

Each step of the floor-4 challenges as the player does it, and the physical spot it uses. This is interior layout only. Moving tokens and showing values belong to the puzzle code, which is not part of this spec.

| Step | Guide text | Prop | World position | Start state |
| --- | --- | --- | --- | --- |
| obstacle | "Boxes block the short aisle. Take the alternate aisle." | `Obstacle`: a pallet with three cardboard boxes (OBS-01) parked in the wall aisle that runs north from the lift to the stock station | pallet x -6.66 to -5.44, z -1.51 to 0.01 | always in place |
| C1 `stock = 3`, `stock = stock + 2` | "The guide highlights the stock board. Place three tokens, add two delivery tokens" | `StockBoard/DisplayBoard` "STOCK" (UI-01) and `StockBoard/StockBin` "S" (STO-02) on the side table beside it. Tokens: three, then two more, of `IntakeTable/ParcelToken1`-`7` (PRP-01) | board (-4.75, 0, -3.9); bin (-6.1, 0.6, -3.9) | bin empty |
| C2 `forms = 4`, `forms = forms + 3` | "Set four forms, add three" | `SupplyCounter/FormsBin` "F", the left end of the counter ledge; four, then three parcel tokens | (-1.95, 1.32, -1.63) | empty |
| C3 `visitors = 2`, `arrivals = 3`, `total = visitors + arrivals` | "Set two visitor tokens and three arrival tokens. Combine" | `VisitorsBin` "V" with `IntakeTable/VisitorToken1`-`2`; `ArrivalsBin` "A" with three parcel tokens; the sum on `SupplyCounter/TotalCounter` (UI-02), caption "TOTAL" | V (-1.35, 1.32, -1.63); A (-0.75, 1.32, -1.63); TOTAL (0, 1.32, -1.63) | bins empty; counter "0" |
| C4 `trays = 2`, `per_tray = 3`, `extra = 1`, `total = ...` | "Place each value at its station, combine them in order" | `TraysBin` "T", `PerTrayBin` "P", `ExtraBin` "E" on the right half of the ledge; `IntakeTable/NumberToken1`-`3` read "2", "3", "1"; the sum on `TotalCounter` | T (0.75, 1.32, -1.63); P (1.35, ...); E (1.95, ...) | empty |

The counter is symmetric. Bins for C2 and C3 are on the left half, bins for C4 are on the right half, and TOTAL, which C3 and C4 share, is in the middle on the room's centre line.

## Sources

| Source | What it requires |
| --- | --- |
| `floor-asset-guide.md`, floor 4 row | Theme "practical storage with clear bin colors". ENV-01 (shell), FUR-01 (counter), STO-01 (shelf and filing cabinet), STO-02 (storage bins and open rack), PRP-01 (tokens), UI-01 (board), UI-02 (counter display). Material and label variant: bins use distinct Godot colours and labels, with one shared bin mesh. C1 stock; C2 forms; C3 visitors and arrivals; C4 tray values. Obstacle: OBS-01 boxes narrow an aisle |
| `floor-challenge-guide.md`, Floor 4 | Objective: add deliveries to existing stock. Concept: addition. Props: stock board, supply bins, delivery tokens. Obstacle: boxes block the short aisle; take the alternate aisle. C1-C4 as in the walkthrough |
| `interior-style-guide.md` | R1-R10. Decor kit: rug, low and side tables, floor lamp, paper, boxes, shelves and cabinets against walls. Planters come from the shell, but the arched shell has none (see Missing) |
| `floor-asset-guide.md`, "Object scenes" | Floors place object scenes, never GLBs. Each scene is `Model`, plus `Body/Collision` (one `BoxShape3D`) for furniture, plus an optional `Text`. Small props on furniture and flat decor have no collision |
| User request (via the coordinator) | Add decor such as planters and pillars, and give every obstacle and furniture piece a collision |

## Room measurements

From `tools/world/measure_room.gd -- 4` and `measure_objects.gd`. Units are metres; +Y is up, -Z is the back wall and +Z is toward the camera.

| Item | Value |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45; tile top at y 0.01 |
| Inner wall faces | left x -6.88, right x 6.88, back z -5.07 (pilaster feet stand out to x ±6.72 and z -4.92) |
| Usable area | x -6.60 to 6.60 (heater covers stand out to x ±6.60), z -4.92 to 4.45 |
| Main entrance | elevator in the left wall, opening z 0.1 to 1.7. The call plate is at z 1.95-2.15, y 1.02-1.38. It is the only entrance |
| Left-wall gaps | windows, not doors: rear z -3.87 to -1.53 (glass from y 1.14), front z 2.45 to 3.47 (glass from y 5.2). Each has a heater cover below it (x -6.85 to -6.60; z -3.84 to -1.56 and 2.48 to 3.44) |
| Left solid wall | z -5.20 to -3.90 (pilaster z -4.75 to -4.25), -1.50 to 0.10 (pilaster z -1.10 to -0.60), 1.70 to 2.42, 3.50 to 4.25 |
| Right-wall gaps | windows: z 2.28 to 3.42 (high glass), -1.57 to 1.17 (glass from y 1.14), -3.82 to -2.68 (glass from y 1.14). Heater covers x 6.60 to 6.85 at z 2.31-3.39, -1.54-1.14, -3.79 to -2.71 |
| Right solid wall | z -5.20 to -3.85 (pilaster -4.75 to -4.25), -2.65 to -1.60 (pilaster -2.38 to -1.88), 1.20 to 2.25 (pilaster 1.48 to 1.98), 3.45 to 4.25 |
| Back wall | solid from y 0 to 4.20 along its whole width (the two back windows, x -5.84 to -4.00 and 4.00 to 5.84, start at y 4.39). Pilasters at x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35 and 6.50 to 7.00 |
| Back-wall decor | floor board x -2.21 to 2.21, y 1.44 to 4.32 ("FLOOR 4 · SUPPLY COUNTER", "ADDITION"); company sign y 4.69 to 5.31; department banner "LOBBY & ADMIN" x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; lobby emblem x 4.20 to 5.64, y 2.28 to 3.72 |
| Wall pilasters | every one runs the full wall height: foot 0 to 0.16, lower shaft to 3.95, capital 3.95 to 4.11, upper shaft 4.11 to 10.00. The wall's crown band is at 4.11 to 4.29 and its wainscot stands out to x ±6.85 |
| Sconces | back doubles x ±2.71 to ±3.49, y 2.60 to 3.07; side sconces at y 2.60 to 3.07 (left z -0.85 and -4.5, right z 1.73, -2.13 and -4.5) |
| Curtains | front window curtains hang at x ±6.65 to ±6.71, z 3.53 to 4.15, from y 1.26 |
| Planters, living wall | none in the arched shell |
| Preview camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. The whole floor is in view; the back wall shows up to about y 7 |
| Editor transform overrides | only `ChapterEmblem` at (4.92, 3, -5.07) |

### Sight-line rule used for every tall piece

From this camera, a piece of height h hides the floor behind it for about h / 1.5 m, and it hides a back-wall point only when the piece's top lies above the ray to that point. Every tall piece below was checked: the stock board, the rack and the two piers leave the banner, clock, emblem, floor board and back sconces in view. The piers stand at the front, so their hidden strips fall only on the empty floor of the alternate aisle and the right-hand floor (see Routes and sight lines).

### Object sizes

Native sizes come from `measure_objects.gd`. Every prop group is placed at **scale 1.5**, as on floors 1 and 2, so the second column is what stands in the room. The two new models (planter, pier) are built to size and placed at scale 1.

| Model | Native w × h × d | At 1.5 | Notes |
| --- | --- | --- | --- |
| `office_desk` | 1.46 × 0.90 × 0.74 | 2.19 × 1.35 × 1.11 | counter ledge on +Z; `office_desk_counter_anchor` (0, 0.8825, 0.25) |
| `display_board` | 1.22 × 1.86 × 0.52 | 1.83 × 2.80 × 0.78 | z -0.30 to 0.22 (feet); label anchor y 1.06 |
| `side_table` | 0.42 × 0.42 × 0.42 | 0.62 cube | top anchor y 0.40 |
| `storage_bin` | 0.31 × 0.23 × 0.33 | 0.47 × 0.34 × 0.49 | open top; contents anchor y 0.018; label anchor (0, 0.10, 0.161) on +Z; materials `kraft_body`, `paper_warm`, `wood_ink_trim` |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32 | label anchor (0, 0.21, 0.065) |
| `work_table` | 1.62 × 0.64 × 0.82 | 2.43 × 0.96 × 1.23 | top anchor y 0.62; shelf anchor y 0.205 |
| `parcel_token` | 0.21 × 0.16 × 0.17 | 0.32 × 0.24 × 0.25 | label anchor (0.03, 0.06, 0.083) |
| `visitor_token` | 0.15 × 0.01 × 0.15 | 0.22 flat | as on floor 1 |
| `number_token` | 0.17 × 0.17 × 0.03 | 0.26 × 0.26 × 0.05 | standing; label anchor (0, 0.08, 0.018) on +Z |
| `pallet` | 1.01 × 0.14 × 0.81 | 1.52 × 0.21 × 1.22 | top anchor y 0.13 |
| `cardboard_box` | 0.48 × 0.36 × 0.38 | 0.72 × 0.54 × 0.57 | OBS-01 shape |
| `open_rack` | 1.23 × 1.43 × 0.47 | 1.84 × 2.14 × 0.70 | shelf anchors y 0.157, 0.577, 0.998, 1.378 (0.24, 0.87, 1.50, 2.07 at 1.5); `paint_sage` frame |
| `filing_cabinet` | 0.50 × 1.12 × 0.57 | 0.75 × 1.68 × 0.85 | `paint_sage` body, brass handles, label anchors on +Z |
| `rug` | 2.72 × 0.025 × 1.82 | 4.07 × 0.04 × 2.72 | `cloth_sage` field |
| `floor_planter` (new) | 0.50 pot, 0.70 foliage, 1.35 tall | scale 1 | see Missing |
| `office_pier` (new) | 0.56 × 4.29 × 0.56 | scale 1 | see Missing |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.56 × 2.11 × 0.56 | `cloth_sage` shade, which becomes cream here (see Finishes) |

## Top-down plan

One character is 0.25 m; character i is centred on x = -7.0 + 0.25 i, so the centre line x 0 falls on a character and the plan shows the counter's symmetry, and each row's z is printed on the right. The back wall is at the top and the camera side at the bottom. `:` outlines the four zones (outlines snap to the 0.25 m grid; the real gaps are in "Routes and sight lines"). The plan was rasterised from the footprints in the Layout table, so it is to scale.

```text
#########################################################  z -5.12
# :::::::::::::::                         ::RRRRRRRRppp #  z -4.88
# :             :                         : RRRRRRRRppp #  z -4.62
# :           ff:                         : RRRRRRRRppp #  z -4.38
# sss BBBBBBB ff:                         :           : #  z -4.12
# sss BBBBBBB   :                         :           : #  z -3.88
whsss BBBBBBB   :                         :           :hw  z -3.62
wh:::::::::::::::                         :           :hw  z -3.38
wh                                        :           :hw  z -3.12
wh:         :  :                         ::           :hw  z -2.88
wh:         :  :                         ::           : #  z -2.62
wh:    IIIII:  :   DDDDDDDDDDDDDDDDDDD   ::         FFF #  z -2.38
wh:    ooooo:  :   DDDDDDDDDDDDDDDDDDD   ::         FFF #  z -2.12
wh:    ooooo:  :   DDDDDDDDDDDDDDDDDDD   ::         FFF #  z -1.88
wh:    ooooo:  :   bbbbbbbbTTTbbbbbbbb   ::           : #  z -1.62
# XXXXPIIIII:  :                         ::           :hw  z -1.38
# XXXXPIvvvI:  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z -1.12
# XXXXPIIIII:  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z -0.88
# XXXXPnnnnn:  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z -0.62
# XXXXPIIIII:  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z -0.38
# XXXXP     :  :    ~~~~~~~~~~~~~~~~~    ::         ttthw  z -0.12
L :         :  :    ~~~~~~~~~~~~~~~~~    ::         ttthw  z 0.12
L :         :  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z 0.38
L :         :  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z 0.62
L :         :  :    ~~~~~~~~~~~~~~~~~    ::           :hw  z 0.88
L :         :  CCC  ~~~~~~~~~~~~~~~~~  CCC:           :hw  z 1.12
L :         :  CCC  ~~~~~~~~~~~~~~~~~  CCC:           : #  z 1.38
L :         :  CCC:::::::::::::::::::::CCC:           : #  z 1.62
# :         :                             :           : #  z 1.88
# :         :                             :           : #  z 2.12
# :         :                             :           :hw  z 2.38
wh:         :                             :           :hw  z 2.62
whfff       :                             :         fffhw  z 2.88
whfff       :                             :         fffhw  z 3.12
wh:         :                             :           :hw  z 3.38
# ppp       :                             :         ppp #  z 3.62
# ppp       :                             :         ppp #  z 3.88
# ppp::::::::                             ::::::::::ppp #  z 4.12
#                                                       #  z 4.38
```

| Mark | Piece |
| --- | --- |
| `#` | wall; `w` window in a side wall; `h` heater cover under a window; `L` elevator opening (the only entrance) |
| `B` `s` `f` | stock board "STOCK" (UI-01, C1); side table holding the STOCK bin "S" (C1); floor lamp beside the board |
| `I` `o` `v` `n` | intake table (work table turned 90°); seven parcel tokens; two visitor tokens; three number tokens "2" "3" "1" |
| `P` `X` | the obstacle: a pallet with three cardboard boxes (OBS-01), blocking the short wall aisle out of the lift |
| `D` `b` `T` | supply counter of two desks (FUR-01); six supply bins on the ledge, F V A on the left and T P E on the right (STO-02); TOTAL counter (UI-02) on the centre line |
| `~` | sage customer rug in front of the counter (accent 1) |
| `C` | two capped piers framing the rug and counter (the requested pillars) |
| `R` | open rack under the emblem with two stock boxes (STO-02, accent 2) |
| `F` | filing cabinet against the right wall, with a file folder on top (STO-01, accent 3) |
| `p` | planters: front-left, front-right, back-right |
| `f` (front left and front right) | floor lamps marking the arrival corner and, mirrored, the front-right corner, each beside a front planter |
| `t` | low side table against the right wall in the middle, with a file folder (balances the intake table) |

## Zones

| Zone | Job | Anchor | Contents | Extent (world) |
| --- | --- | --- | --- | --- |
| 1 Arrival and intake | where deliveries arrive: the lift landing and the intake table that holds every token | the intake table, turned 90° so its long side faces the lift | lift landing (kept clear), intake table with 7 parcel, 2 visitor and 3 number tokens, the obstacle pallet in the wall aisle, front-left planter and floor lamp | x -6.60 to -4.00, z -2.75 to 4.20 |
| 2 Stock station | C1: the stock board and its bin | the stock board under the banner and clock | stock board "STOCK", side table with the STOCK bin "S", floor lamp on the board's right | x -6.60 to -3.05, z -4.90 to -3.30 |
| 3 Supply counter | the focal point: every C2-C4 bin and the TOTAL display, on the centre line | the long counter (two desks) under the floor board | counter, TOTAL counter on the centre line, six bins, sage rug, two piers at the rug's front corners | x -3.30 to 3.30, z -2.75 to 1.70 |
| 4 Back stock and right wall | shows that the room is stocked, and balances the stock board and the intake table on the right | the open rack under the emblem | open rack with two boxes on one shelf, back-right planter, filing cabinet with a file folder, a low side table with a folder in the right middle, front-right floor lamp and planter | x 3.40 to 6.60, z -4.95 to 4.20 |

The zones do not overlap. Zones 1 and 2 are separated by the cross aisle (z -3.57 to -2.56, 1.0 m), zones 1 and 3 by the alternate aisle (x -4.09 to -2.20, 1.89 m), and zones 3 and 4 by more than 1.7 m of open floor.

## Layout

Every group is a `Node3D` under `Props`. Group positions are world positions. "Local" is the child's position as typed in Godot, inside a group at **scale 1.5** (world = origin + 1.5 × local). The `Piers` and `Planters` groups are at scale 1. Turns are about Y, and +Z faces the camera.

| Group (world origin, scale) | Piece | Scene or model | Asset ID | Purpose | Local position | World centre and footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `StockBoard` (-4.75, 0, -3.9), 1.5 | `DisplayBoard` | `display_board.tscn` (Editable Children), `Text` "STOCK" | UI-01 | C1 stock board | (0, 0, 0) | x -5.67 to -3.84, z -4.35 to -3.57 | 0° | +Z | yes |
| | `SideTable` | `side_table.tscn` | decor | holds the STOCK bin beside the board (R4) | (-0.967, 0, 0) | (-6.20, 0, -3.9); x -6.51 to -5.89, z -4.21 to -3.59 | 0° | - | yes |
| | `StockBin` | `storage_bin.tscn` (new scene), `Text` "S", brass finish | STO-02 | C1 home for stock tokens | (-0.967, 0.4, 0) | (-6.20, 0.6, -3.9) | 0° | label +Z | no |
| | `StockBin/Caption` | `Label3D` (floor-owned child) | - | "S", lying flat just above the bin's rim, ink outline, floor 2 style | (0, 0.26, 0) in the bin, -90° about X | (-6.20, 0.99, -3.9) | - | up | no |
| | `FloorLamp` | `floor_lamp.tscn`, cream shade | decor | marks the zone's corner and frames the board | (0.9, 0, -0.267) | (-3.4, 0, -4.30); x -3.68 to -3.12, z -4.58 to -4.02 | 0° | - | yes |
| | `FileFolder` | `file_folder.tscn` (new scene) | decor | small item at the foot of the board, between its face and its front foot (R7) | (0.4, 0, 0.167) | (-4.15, 0, -3.65); x -4.41 to -3.89, inside the board's footprint | 0° | +Z | no |
| `IntakeTable` (-4.7, 0, -1.35), 1.5 | `WorkTable` | `work_table.tscn` (new scene) | FUR-03 (see Decisions) | the intake table, the island between the two aisles | (0, 0, 0) | x -5.31 to -4.09, z -2.56 to -0.14; top y 0.93 | 90° | long side to the lift | yes |
| | `ParcelToken1`-`3` | `parcel_token.tscn` (new scene), empty `Text` | PRP-01 | delivery tokens (C1 stock and deliveries, C2 forms, C3 arrivals) | (-0.25, 0.62, -0.6), (0, 0.62, -0.6), (0.25, 0.62, -0.6) | x -5.075, -4.7, -4.325; y 0.93; z -2.25 | 0° | +Z | no |
| | `ParcelToken4`-`6` | the same | PRP-01 | the same | x as above, local z -0.35 | z -1.875 | 0° | +Z | no |
| | `ParcelToken7` | the same | PRP-01 | the same; seven covers C2, the largest count | (0, 0.62, -0.1) | (-4.7, 0.93, -1.5) | 0° | +Z | no |
| | `VisitorToken1`-`2` | `visitor_token.tscn` | PRP-01 | C3 visitor tokens | (-0.15, 0.62, 0.2), (0.15, 0.62, 0.2) | (-4.925 and -4.475, 0.93, -1.05) | 0° | up | no |
| | `NumberToken1`-`3` | `number_token.tscn`, `Text` "2", "3", "1" | PRP-01 | C4 values: trays, per_tray, extra | (-0.25, 0.62, 0.5), (0, 0.62, 0.5), (0.25, 0.62, 0.5) | x -5.075, -4.7, -4.325; y 0.93; z -0.6 | 0° | +Z | no |
| `Obstacle` (-6.05, 0, -0.75), 1.5 | `Pallet` | `pallet.tscn` (new scene) | OBS-01 (base) | a delivery pallet parked in the wall aisle just out of the lift | (0, 0, 0) | x -6.66 to -5.44, z -1.51 to 0.01; top y 0.195 | 90° | - | yes |
| | `Box1` | `cardboard_box.tscn` | OBS-01 | blocks the short aisle | (0, 0.13, -0.25) | (-6.05, 0.195, -1.125) | 8° (deliberately off-square, the R3 exception) | label +Z | yes |
| | `Box2` | `cardboard_box.tscn` | OBS-01 | the same | (0.02, 0.13, 0.22) | (-6.02, 0.195, -0.42) | -6° | label +Z | yes |
| | `Box3` | `cardboard_box.tscn` | OBS-01 | stacked on Box1 | (-0.03, 0.488, -0.23) | (-6.095, 0.73, -1.095) | 15° | label +Z | yes |
| `SupplyCounter` (0, 0, -2.0), 1.5 | `DeskLeft`, `DeskRight` | `office_desk.tscn` | FUR-01 | one long supply counter, the focal point | (-0.74, 0, 0), (0.74, 0, 0) | together x -2.20 to 2.20, z -2.50 to -1.39 | 0° | ledge on +Z | yes |
| | `TotalCounter` | `numeric_counter.tscn`, `Text` "0" | UI-02 | the TOTAL display for C3 and C4, on the room's centre line | (0, 0.8825, 0.25) | (0, 1.32, -1.625) | 0° | +Z | no |
| | `TotalCounter/Caption` | `Label3D` (floor-owned child) | - | "TOTAL", lying flat just above the counter's top, ink outline, like floor 2's captions | (0, 0.39, 0) in the counter, -90° about X | (0, 1.91, -1.625) | - | up | no |
| | `FormsBin` | `storage_bin.tscn`, `Text` "F" | STO-02 | C2 forms | (-1.3, 0.8825, 0.25) | (-1.95, 1.32, -1.625) | 0° | label +Z | no |
| | `FormsBin/Caption` | `Label3D` | - | the bin's letter, flat just above its rim, ink outline | (0, 0.26, 0) in the bin, -90° about X | (-1.95, 1.71, -1.625) | - | up | no |
| | `VisitorsBin` | the same, "V" | STO-02 | C3 visitors | (-0.9, 0.8825, 0.25) | (-1.35, 1.32, -1.625) | 0° | label +Z | no |
| | `VisitorsBin/Caption` | `Label3D` | - | the bin's letter, flat just above its rim, ink outline | (0, 0.26, 0) in the bin, -90° about X | (-1.35, 1.71, -1.625) | - | up | no |
| | `ArrivalsBin` | the same, "A" | STO-02 | C3 arrivals | (-0.5, 0.8825, 0.25) | (-0.75, 1.32, -1.625) | 0° | label +Z | no |
| | `ArrivalsBin/Caption` | `Label3D` | - | the bin's letter, flat just above its rim, ink outline | (0, 0.26, 0) in the bin, -90° about X | (-0.75, 1.71, -1.625) | - | up | no |
| | `TraysBin` | the same, "T" | STO-02 | C4 trays | (0.5, 0.8825, 0.25) | (0.75, 1.32, -1.625) | 0° | label +Z | no |
| | `TraysBin/Caption` | `Label3D` | - | the bin's letter, flat just above its rim, ink outline | (0, 0.26, 0) in the bin, -90° about X | (0.75, 1.71, -1.625) | - | up | no |
| | `PerTrayBin` | the same, "P" | STO-02 | C4 per_tray | (0.9, 0.8825, 0.25) | (1.35, 1.32, -1.625) | 0° | label +Z | no |
| | `PerTrayBin/Caption` | `Label3D` | - | the bin's letter, flat just above its rim, ink outline | (0, 0.26, 0) in the bin, -90° about X | (1.35, 1.71, -1.625) | - | up | no |
| | `ExtraBin` | the same, "E" | STO-02 | C4 extra | (1.3, 0.8825, 0.25) | (1.95, 1.32, -1.625) | 0° | label +Z | no |
| | `ExtraBin/Caption` | `Label3D` | - | the bin's letter, flat just above its rim, ink outline | (0, 0.26, 0) in the bin, -90° about X | (1.95, 1.71, -1.625) | - | up | no |
| | `Rug` | `rug.tscn` | decor | the customer mat where the player stands; accent 1 | (0, 0, 1.35) | x -2.04 to 2.04, z -1.34 to 1.39 | 0° | - | no |
| | `FileFolder` | `file_folder.tscn` | decor | a folder on the free back half of `DeskLeft`, behind the ledge (R7) | (-1.1, 0.62, -0.3) (on `office_desk_top_anchor`'s height) | (-1.65, 0.93, -2.45) | 0° | +Z | no |
| `Piers` (0, 0, 1.4), 1 | `PierLeft`, `PierRight` | `office_pier.tscn` (new model and scene) | decor | the requested pillars: a symmetric frame at the rug's front corners, so the camera looks at the counter between them | (-3.0, 0, 0), (3.0, 0, 0) | x ±2.72 to ±3.28, z 1.12 to 1.68; 4.29 tall | 0° | - | yes |
| `BackStock` (4.9, 0, -4.65), 1.5 | `OpenRack` | `open_rack.tscn` (new scene) | STO-02 | stock shelving under the emblem; accent 2 | (0, 0, 0) | x 3.98 to 5.82, z -5.00 to -4.30; 2.14 tall | 0° | +Z | yes |
| | `StockBox1` | `cardboard_box.tscn`, body off | decor | stock, both boxes on shelf 2 | (-0.3, 0.577, 0) | (4.45, 0.87, -4.65); x 4.09 to 4.81 | 0° | label +Z | no (inside the rack's box) |
| | `StockBox2` | `cardboard_box.tscn`, body off | decor | stock on shelf 2, 0.1 m from `StockBox1` | (0.25, 0.577, 0) | (5.275, 0.87, -4.65); x 4.92 to 5.64 | 0° | label +Z | no (inside the rack's box) |
| | `FilingCabinet` | `filing_cabinet.tscn` (new scene), no `Text` | STO-01 | a records cabinet on the right wall's solid section; accent 3 | (0.893, 0, 1.7) | (6.24, 0, -2.1); x 5.82 to 6.67, z -2.47 to -1.73 | -90° | drawers to -X (into the room) | yes |
| | `FileFolder` | `file_folder.tscn` (new scene) | decor | small desk-top item on the cabinet | (0.893, 1.118, 1.7) | (6.24, 1.68, -2.1) | 0° | +Z | no |
| `Planters` (0, 0, 0), 1 | `PlanterFrontLeft` | `floor_planter.tscn` (new model and scene) | decor | frames the arrival corner | (-6.2, 0, 3.85) | foliage x -6.55 to -5.85, z 3.50 to 4.20 | 0° | - | yes |
| | `PlanterFrontRight` | the same | decor | mirrors it at the front-right corner | (6.2, 0, 3.85) | foliage x 5.85 to 6.55 | 0° | - | yes |
| | `PlanterBackRight` | the same | decor | the plant at the end of the rack (R4) | (6.20, 0, -4.55) | pot x 5.95 to 6.45; foliage x 5.85 to 6.55, z -4.90 to -4.20 | 0° | - | yes |
| `ArrivalCorner` (-6.25, 0, 2.95), 1.5 | `FloorLamp` | `floor_lamp.tscn`, cream shade | decor | lights the lift landing's corner beside the planter | (0, 0, 0) | x -6.53 to -5.97, z 2.67 to 3.23; 0.07 off the heater cover | 0° | - | yes |
| `RightCorner` (6.25, 0, 2.95), 1.5 | `FloorLamp` | `floor_lamp.tscn`, cream shade (`paper_warm`) | decor | mirrors `ArrivalCorner` at the front-right corner (R6) | (0, 0, 0) | x 5.97 to 6.53, z 2.67 to 3.23; 0.07 off the heater cover | 0° | - | yes |
| `RightMiddle` (6.20, 0, 0.0), 1.5 | `SideTable` | `side_table.tscn` | decor | a low piece in the right middle that answers the intake table's mass (R6); 0.43 m tall, so the counter stays the focal point | (0, 0, 0) | x 5.89 to 6.51, z -0.31 to 0.31; 0.09 off the heater cover | 0° | - | yes |
| | `FileFolder` | `file_folder.tscn` | decor | the side table's item (R4) | (0, 0.4, 0) | (6.20, 0.6, 0.0) | 0° | +Z | no |

`cardboard_box.tscn` already has a collision body. On `StockBox1` and `StockBox2`, turn the body off or delete `Body`, because the rack's box already encloses them. On the obstacle boxes, keep it.

`FloorObjectConfig.interactive_objects` (currently empty), in floor 1's and floor 2's format: `Props/StockBoard/DisplayBoard`, `Props/StockBoard/StockBin`, `Props/SupplyCounter/TotalCounter`, `Props/SupplyCounter/FormsBin`, `VisitorsBin`, `ArrivalsBin`, `TraysBin`, `PerTrayBin` and `ExtraBin`, `Props/IntakeTable/ParcelToken1`-`7`, `VisitorToken1`-`2` and `NumberToken1`-`3`. Decor, the obstacle, the piers and the planters are not interactive.

## Routes and sight lines

| Check | Result |
| --- | --- |
| Elevator opening | fully clear (z 0.1 to 1.7, with a landing 1.6 m deep to the intake table's line). The pallet's south end (z 0.01) is 0.09 m north of the opening, and the call plate (z 1.95 to 2.15) has nothing in front of it |
| Short aisle (blocked) | the wall aisle from the lift north to the stock station, x -6.60 to -5.31 (1.29 m when clear). Along the pallet (z -1.51 to 0.01) the gaps that remain are 0.19 m to the wainscot (x -6.85), 0.10 m at the `Left07` pilaster (x -6.76, z -1.10 to -0.60) and 0.13 m to the intake table (x -5.31). The repository has no player body yet (no `CharacterBody3D` or `CapsuleShape3D` in any scene), so any player capsule wider than 0.2 m is blocked. The boxes add height (0.73 to 1.27 m), so the pallet cannot be stepped over. This aisle fails R5 on purpose |
| Alternate aisle | east of the intake table, x -4.09 to -2.20 (1.89 m). It turns west along the cross aisle (z -3.57 to -2.56, 1.0 m) to the board and the STOCK bin |
| Lift to counter | open floor along z 0.1 to 1.12 (1.02 m wide where it passes the left pier), then onto the rug. The player stands on the rug, 0.5 m in front of the ledge |
| Behind the counter | 2.42 m from the desks' backs (z -2.50) to the back pilasters (z -4.92); kept empty |
| Gaps between groups | intake table to counter 1.89; board to intake table 1.0 (in z); stock lamp to counter 1.52 (in z); piers to rug 0.68; piers to intake table 1.26 (in z); rack to filing cabinet 1.83 (in z); filing cabinet to the right side table 1.42 (in z); right side table to the right pier 2.61 and to the rug 3.85; front planters and both corner lamps to everything else over 2 m |
| Gaps within groups | board to side table 0.22 and to lamp 0.16; the board's folder 0.21 from the stock lamp; bins 0.13 apart; the outer bins are 0.02 inside the desks' ends; the ARRIVALS and TRAYS bins are 0.08 from the TOTAL counter; rack boxes 0.11 apart on shelf 2 (tops at y 1.41, under shelf 3 at 1.50); both corner lamps 0.27 from their planters; back-right planter's pot 0.13 and foliage 0.03 from the rack (a planned plant at the end of the rack) |
| Wall offsets | side table 0.09 from the heater cover (x -6.60); stock lamp 0.34 from the back pilaster foot; rack 0.07 off the back wall; filing cabinet 0.05 from the `Right05` pilaster foot (x 6.72) and 0.21 from the wall between the pilasters; right side table and front-right lamp 0.09 and 0.07 from the heater covers; back-right planter's foliage 0.17 from the `Right06` pilaster foot; front planters 0.05 to 0.3 off the walls |
| Board and banner | the stock board's top (y 2.80 at z -3.9) projects onto the back wall at about y 1.4, so the banner (y 2.30 and up) and the clock stay in view above it |
| Stock lamp | its top (2.11 at z -4.30) projects onto the back wall at about y 1.2, below the back double sconce (y 2.60) and the banner |
| Folders | the desk folder (y 0.93 to 1.33, z -2.45) sits in the gap between the FORMS and VISITORS bins' sight lines: the ray from its base passes the bins' back face (z -1.87) at y 1.78, above their rims (1.66) and the flat captions (1.71), so it shows over the bins. The board folder stands in front of the board's face; the set-dresser checks that it does not cut the easel's front foot. The side-table and cabinet folders are on open tops |
| Right side | the right side table is 0.43 m tall, the front-right lamp stands at the room's front edge, and both are outside the lines from the camera to the counter, bins and TOTAL caption |
| Rack and emblem | the rack's top (2.14 at z -4.65) hides the wall only up to about y 2.0, below the emblem's base (y 2.28) |
| Piers | each 4.29 m pier at z 1.4 hides a floor strip from z 1.12 back to about z -1.08, running diagonally out to x ±3.9. That strip is empty floor in the alternate aisle (left) and open floor (right). The ray over a pier's top lands on the floor, so it hides nothing on the back wall. The rays to the outer bins (x ±1.95) pass the piers at x ±1.44, and the rays to the intake table's tokens pass above them (y 4.37 at the nearest), so every prop stays visible |
| Tokens | the intake table top (y 0.93) has nothing taller in front of it on the camera side. The obstacle boxes are west of and behind the tokens, never between them and the camera |
| Clear floor | the footprints cover about 19 m² of the 120 m² usable floor, so well over a third stays clear (the front third of the room is open) |

## Finishes

Each finish is a material override on the instance's `Model` meshes (turn on Editable Children for the instance and its `Model`, as floor 2 does). The shared scenes stay unchanged.

| Piece | Material | Becomes | Why |
| --- | --- | --- | --- |
| `StockBin` | `kraft_body` | `bin_brass` #c9a24a | C1, the stock bin, matches the room's brass trim |
| `FormsBin` | `kraft_body` | `bin_sky` #8fb0d0 | light blue |
| `VisitorsBin` | `kraft_body` | `bin_terracotta` #c27a55 | terracotta, from the art direction's floor palette |
| `ArrivalsBin` | `kraft_body` | `bin_plum` #8e6a8e | plum |
| `TraysBin` | `kraft_body` | `bin_charcoal` #4a4440 | near black |
| `PerTrayBin` | `kraft_body` | `bin_navy` #3f5577 | dark blue, clearly darker than FORMS |
| `ExtraBin` | `kraft_body` | `bin_stone` #b8b4aa | pale grey |
| all bins | `paper_warm`, `wood_ink_trim`, `ink_outline` | unchanged | the cream label panel carries the letter on every bin |
| all three floor lamps | `cloth_sage` (shade) | `paper_warm` #f4ecd8 | keeps sage to three uses (R8) |
| desks, rug, rack, cabinet | - | unchanged | the warm wood counter and the sage rug, rack and cabinet are already the theme. No override |

The seven bin colours are the guide's required "distinct colours" variant. They are told apart by hue (brass, terracotta, plum, blue) and by value (charcoal, navy, stone, sky), and none is close to the `wood_warm` #a86e3c counter or to signal red, green or teal. They are not part of the R8 accent count. The bin labels are `Label3D` letters in Fredoka on each bin's `storage_bin_label_anchor`, ink-coloured, sized to fill the cream label panel, following floor 1's and floor 2's single-letter captions.

## Style check

| Rule | How the design meets it | Expected score |
| --- | --- | --- |
| R1 Zones | Four zones (arrival and intake, stock station, supply counter, back stock), each with one job and one anchor, separated by aisles of 1.0 m or more | 5 |
| R2 Focal point | The counter and its TOTAL display sit on the centre line under the floor board, the bins are mirrored 3 + 3, and two piers frame the rug symmetrically. Nothing tall stands between the counter and the camera | 5 |
| R3 Alignment | Everything is square (0°, 90° or -90°). The bins are evenly spaced 0.6 m apart, and the tokens are in rows. The obstacle boxes are deliberately off-square. World positions are on the 0.05 m grid except the desks at ±1.11 and the cabinet at 6.24, set by the desks' join and the pilaster foot; some locals become thirds because of scale 1.5, as on floor 2 | 4 |
| R4 Groupings | The board has its bin table, lamp and a folder at its foot, the counter has its bins and display, the intake table has its tokens, the rack has its boxes and a plant at its end, the cabinet and the right side table each have a folder, and the obstacle boxes sit on a pallet | 5 |
| R5 Clearance | Every route is 1.0 m or more; groups are 0.68 m or more apart; wall pieces are 0.05-0.1 m off. The blocked short aisle fails on purpose (the obstacle) | 4 |
| R6 Balance | Tall pieces alternate across the view: board and lamp (left back), counter (centre), rack and planter (right back), cabinet (right middle), the two piers (front, mirrored), and the two front planters each with a corner lamp (mirrored). The low intake table and pallet on the left are answered by the low side table in the right middle. Everything in front of the counter is low except the framing piers | 4 |
| R7 Restraint | About 16% of the floor is covered. Small decor per zone: zone 1 a planter and a lamp (2; the intake table holds only counted tokens), zone 2 a lamp and a folder at the board's foot (2), zone 3 a folder on the counter's back half and the rug (2), zone 4 two stock boxes, two folders, a planter and a lamp. There are no loose tokens, bins, trays or paper as decor | 4 |
| R8 Palette | Warm wood, kraft, brass and cream. The sage accent appears three times (rug, rack, cabinet), and the lamp shades are made cream so it stays at three. The bin colours are the guide's required variant (see Finishes) | 4 |
| R9 Storytelling | It reads as "a stockroom counter: deliveries on a table by the lift, colour-coded bins on the counter, a stock board, stocked shelves". The pallet of boxes parked in the aisle just out of the lift is plausible | 5 |
| R10 Readability | The board, TOTAL caption, bin letters and tokens all face the camera with nothing in front of them. Each bin also carries a flat raised caption (floor 2 style), so its letter reads from above at the overview distance. The floor board, banner, clock and emblem stay visible (see sight lines) | 4 |

## Missing

### Models (environment-artist, decor)

| Model | Brief |
| --- | --- |
| `floor_planter.glb` | **Purpose:** a free-standing floor planter for the arched-shell floors (3-8, 26-27), which have no shell planters; frames zones. **Size:** built at scale 1; a square pot 0.50 × 0.50 × 0.50 m, a rounded leafy plant reaching 1.35 m in total, foliage spread 0.70 m. Origin at the bottom centre. **Materials:** a `wood_warm` pot with `wood_ink_trim` edges and one `brass` band 0.05 m below the rim; leaves in the same three greens as `decor_lounge_planters` (dark, mid, light) so every plant in the building matches; `ink_outline`. **Silhouette:** a crisp square box under a soft leaf mass slightly taller than it is wide; low-poly, no thin stems. Scene `floor_planter.tscn` with one `BoxShape3D` 0.50 × 1.00 × 0.50 at y 0.50 |
| `office_pier.glb` | **Purpose:** the free-standing pillar the user asked for. It is deliberately a short, capped pier, not a copy of the shell's pilasters (those run to the 10 m top beam; a full-height column here would hide the banner and a back sconce). **Size:** built at scale 1; foot 0.56 × 0.16 × 0.56, a square shaft 0.44 × 0.44 from y 0.16 to 3.95, a capital 0.56 × 0.16 × 0.56 from y 3.95 to 4.11, and a brass ball finial 0.18 m high on top (to y 4.29). A brass band at y 0.97 to 1.05 lines up with the wall rail. Origin at the bottom centre. **Materials:** the same surfaces as the wall pilasters in `walls_arched.glb`, using the same material names: `Office_Trim` foot, `Office_Pilaster` shaft, `Office_ArchStone` capital (cream stone), plus `brass` band and finial and `ink_outline`. **Silhouette:** a freestanding pier that matches the wall pilasters below the capital: a stepped foot, a plain shaft and a cream stone capital, topped by a brass finial so the top reads as finished rather than cut off. Scene `office_pier.tscn` with one `BoxShape3D` 0.56 × 4.29 × 0.56 at y 2.145 |

There are no missing interactive models. The board, bins, counter display and tokens all exist (`display_board`, `storage_bin`, `numeric_counter`, `parcel_token`, `visitor_token`, `number_token`), so the interactables-artist has nothing to build.

### Object scenes (set-dresser)

These GLBs exist but have no object scene yet. Build each like the existing ones (`Model`, plus `Body/Collision` with one `BoxShape3D` around the mesh bounds, plus an optional `Text`), and add them to `features/world/scenes/objects/objects.txt` and to the asset guide's "Object scenes" table.

| Scene | Collision (native units) | `Text` |
| --- | --- | --- |
| `storage_bin.tscn` | none (it sits on furniture, like `paper_tray`) | empty `Label3D` at `storage_bin_label_anchor`, facing +Z |
| `parcel_token.tscn` | none (token) | empty `Label3D` at `parcel_token_label_anchor` |
| `file_folder.tscn` | none (desk-top item) | none |
| `work_table.tscn` | 1.62 × 0.64 × 0.82 at y 0.32 | none |
| `pallet.tscn` | 1.01 × 0.14 × 0.81 at y 0.07 | none |
| `open_rack.tscn` | 1.23 × 1.43 × 0.47 at y 0.715 | none |
| `filing_cabinet.tscn` | 0.50 × 1.12 × 0.57 around the mesh bounds (the tall side is at z 0.07) | none (its label anchors are unused on this floor) |
| `floor_planter.tscn`, `office_pier.tscn` | as in the model briefs | none |

On each `PierLeft` and `PierRight` instance, the set-dresser applies the shell's own materials from `features/world/resources/office/materials/` as surface overrides: `Office_Trim.tres` on the foot, `Office_Pilaster.tres` on the shaft and `Office_ArchStone.tres` on the capital. The piers then take the floor theme's colours exactly as the wall pilasters do.

### Materials

`bin_brass`, `bin_sky`, `bin_terracotta`, `bin_plum`, `bin_charcoal`, `bin_navy` and `bin_stone` (see Finishes), each a matte `StandardMaterial3D` (roughness 0.9). The bins return on floor 7 ("reuse Floor 4 bins"), so keep these with the shared office materials rather than in the floor scene.

## Decisions and open questions

| Topic | Decision or question | Recommendation |
| --- | --- | --- |
| "Narrow" or "block" | The asset guide says the boxes "narrow an aisle"; the challenge guide says they "block the short aisle" and the player takes the alternate one | Block it (gaps of 0.10 to 0.19 m), because the step needs a real detour. Record the deliberate R5 failure for the room-critic. Re-check the gaps against the player capsule once a player body exists |
| Pillars | The user asked for pillars. The arched shell already has full-height wall pilasters every 3-4 m (the back pair at x ±3.1 frames the floor board). A full-height free-standing column cannot work here: at the counter's ends it would hide the banner and a back sconce. This spec adds two capped piers at the rug's front corners instead | Build the piers. If the critic or the user does not want free-standing pillars, delete the `Piers` group; nothing else depends on it, and the shell pilasters remain the room's pillars |
| Planters | The decor kit says planters come with the shell, but the arched shell has none, and `decor_lounge_planters.glb` is one baked module laid out for the lounge's walls | Build `floor_planter.glb` and reuse it on floors 3-8 |
| R7 small decor | Every free surface in zone 1 holds a counted prop, and paper or trays would read as the counted forms (C2) and trays (C4). The room-critic scored R7 at 3; the side-table fallback did not fit (the S bin leaves 0.07 m) | Done in fix round 1: file folders at the board's foot (zone 2), on the counter's back half (zone 3) and on the right side table. A folder does not resemble any counted prop. The intake table stays as it is |
| Token types | The guide names "delivery tokens", "visitor tokens", "arrival tokens" and "values". The spec uses `parcel_token` for stock, deliveries, forms and arrivals, `visitor_token` for visitors (as on floor 1), and `number_token` for the C4 values | Keep this. If arrivals should be people, swap three parcels for `guest_token`; the layout stays the same |
| Token count | Seven parcels cover the largest challenge (C2 needs 4 + 3); C1 uses five and C3 uses three. Floor 1 also supplies more than each step needs | Keep seven; the puzzle code decides which ones a step uses |
| Bin labels | Single letters (S, F, V, A, T, P, E) for the overview camera, following floors 1 and 2. The full variable names belong to the puzzle UI | Done in fix round 1: each bin keeps its `Text` letter and also gets a flat raised `Caption`, as floor 2's fix round did |
| Rack boxes and parcels | The two closed boxes on the rack share the kraft look of `parcel_token`, but they are 2.3 times its size and are not loose. `wooden_crate` does not fit: at scale 1.5 it is 0.66 m tall, more than the 0.63 m between the rack's shelves | Done in fix round 1: both boxes sit together on shelf 2, at eye level, so the rack reads as a stocked shelf rather than as scattered parcels. If they still confuse players, use one crate on the rack's top (its top at 2.73 projects onto the back wall at about y 2.1, below the emblem) |
| Intake table asset | `work_table` is FUR-03, which the floor-4 row does not list. The row's FUR-01 desk has a raised ledge and drawers that read as a reception counter, and two desks are already the supply counter | Use `work_table`, because it already exists and reads as an intake table. If the guide must be matched exactly, use a third `office_desk` turned 90° (ledge toward the lift) at the same spot; its footprint (1.11 × 2.19) fits the same aisles |
| No staff chair | FUR-02 is not in the floor's row, so the counter has no chair behind it (floor 1 had one) | No chair; the ledge items are the counter's group (R4) |
| Bins on the ledge | A bin is 0.49 m deep and the ledge 0.48 m, so each bin overhangs by 4 mm at the front and back | Accept it; it cannot be seen from this camera |
