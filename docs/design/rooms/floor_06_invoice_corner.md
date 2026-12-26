# Floor 6: Invoice Corner, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_06_invoice_corner.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`), `lighting_dusk_rain.tscn` (`LightingDuskRain`), `PreviewCamera` (keep as is), and the existing `Flicker` AnimationPlayer (keep as is: it pulses `LightingDuskRain/Lamps/Lamp00` at (0, 3.2, -2.9) and the shell's picture light over the floor board on a 7 s loop). This spec adds no timers and does not change the pattern |
| Theme | `features/world/resources/office/themes/floor_06_invoice_corner.tres` (walls pale blue-grey #d4dce1, grey checker tiles #686d72 / #595e62, grout #393c3f, trim slate blue #647c95) |
| Concept | "An accounts counter after hours": the invoice board stands under the flickering lamp at the back, the clerk works from the aisle behind a dark walnut checking desk whose TOTAL display faces the clients, and fee tokens and the base-value tile wait on the desk's work top. Three amber emergency lights and six floor arrows mark the lit route from the lift round the left side into the clerk's aisle |
| Status | Approved and built |
| Test | `features/world/tests/unit/objects/test_floor_06_props.gd` (to be written by the set-dresser, like floors 1, 2, 4 and 5) |

## Story

A formal accounts corner where the clerk reads each bill on the invoice board, works out the repeated fee with the fee tokens before adding the base-value tile on the checking desk, and the desk's TOTAL display shows the result to the waiting clients, while the lamp over the board flickers and amber emergency lights mark the safe way in.

**Accent:** slate blue, from the theme's trim #647c95, built as `cloth_slate` Color(0.31, 0.46, 0.61). In the camera render it samples at hue 213-216° and saturation 0.34-0.39, which reads slate. The trim #647c95 turned grey under the warm dusk light, (0.37, 0.47, 0.60) rendered grey-lavender (hue 231°, saturation 0.18), and (0.25, 0.45, 0.64) rendered royal blue (saturation 0.51). It is used four times: the clerk's chair, the client corner rug, the client corner lamp shade and the front-right lamp shade. The emergency amber (lens and arrows) is a signal colour meaning attention, not the accent (see R8).

## Challenge walkthrough

Each step of the floor-6 challenges as the player does it, and the physical spot it uses. This is interior layout only. Showing values, moving tokens and checking results belong to the puzzle code, which is not part of this spec.

| Step | Guide text | Prop | World position | Start state |
| --- | --- | --- | --- | --- |
| obstacle | "Lights flicker by the board. Use the emergency-lit route." | The existing `Flicker` dims `Lamp00` and the picture light over the board area. `Props/Obstacle/EmergencyLight1`-`3` (OBS-04, steady amber, not in `Flicker`) and `RouteArrow1`-`6` mark the route: out of the lift, north along the left wall, then east along z -3.00 into the clerk's aisle between the invoice board and the checking desk | lights (-6.76, 2.00, -0.85), (-6.76, 2.00, -4.50), (-3.10, 2.00, -4.96); arrows x -5.40 (z -0.20, -1.20, -2.20) and z -3.00 (x -4.60, -3.70, -2.80) | always in place, lights always on |
| C1 `base = 10`, `fee = 2`, `total = base + fee * 3` | "The guide points to the fee operation. Calculate the repeated fee first, add the base amount" | `InvoiceBoard/Board` (UI-01) shows the invoice; `CheckingDesk/FeeToken1`-`3` (PRP-01) are the fee repeated three times; `CheckingDesk/BaseTile` (PRP-01) is the base; `CheckingDesk/TotalCounter` (UI-02) shows 16 | board (0, 0, -3.85); tokens (-1.60, -1.20, -0.80; 0.93, -1.40); tile (0.80, 0.93, -1.40); TOTAL (0, 1.32, -0.925) | board "INVOICE", tokens blank, tile blank, TOTAL "0" |
| C2 `starting = 20`, `used = 3`, `total = starting - used * 2` | "Calculate the multiplied amount before subtracting it" | two fee tokens (used × 2), the base tile as the starting value, TOTAL 14 | as C1 | as C1 |
| C3 `a = 4`, `b = 2`, `c = 3`, `total = a + b * c` | "Work out the multiplication first, then add the remaining value" | three fee tokens (b repeated c times), the base tile as `a`, TOTAL 10 | as C1 | as C1 |
| C4 `base = 6`, `rate = 2`, `extra = 4`, `total = base * rate + extra` | "Act out multiplication, then addition. Explain why the multiplication happens first" | two fee tokens (base × rate), the base tile as `extra`, TOTAL 16 | as C1 | as C1 |

**Counts.** Each counted prop has the largest count any challenge needs. Fee tokens: 3, because the most repeated copies any challenge needs is three (C1 fee × 3, C3 b × c). C2 and C4 use two. Base-value tile: 1. Every challenge adds or subtracts exactly one single value (C1 base, C2 starting, C3 a, C4 extra), so one tile whose text the puzzle sets per challenge is enough (see Decisions). No decor on this floor is a number token or a tile. The paper stacks and folders are flat or upright sheets in cream, a different shape and colour from the kraft tokens and the navy tile.

The station is on the room's centre line: the invoice board under the floor board, the TOTAL display in the middle of the desk's raised ledge, and the board framed by two matching side tables. The fee tokens sit on the left half of the desk's work top and the base tile on the right half, so the left-to-right order on the desk follows "fee × count, then + base".

## Sources

| Source | What it requires |
| --- | --- |
| `floor-asset-guide.md`, floor 6 row | Theme "formal dark blue and grey". ENV-01 (shell), ENV-04 (standard light fixture), FUR-01 (desk), FUR-02 (visitor and office chair), PRP-01 (tokens), UI-01 (board), UI-02 (total display), OBS-04 (emergency light). Material variant: darker desk finish. Invoice values use Godot text on the shared display. C1 base and fee; C2 starting and used values; C3 expression values; C4 base, rate and extra. Obstacle: ENV-04 light flickers; OBS-04 lights the emergency route |
| `floor-challenge-guide.md`, Floor 6 (lines 280-337) | Objective: check invoices with base amounts and repeated fees. Concept: order of operations. Props: invoice board, fee tokens, base-value tiles, total display. Obstacle: lights flicker by the board; use the emergency-lit route. C1-C4 as in the walkthrough |
| `interior-style-guide.md` | R1-R10. Decor kit: rug, low and side tables, floor lamp, paper, boxes, shelves and cabinets against walls. Paper is decor here (the counted props are tokens and a tile, not paper) |
| `floor-asset-guide.md`, "Object scenes" | Floors place object scenes, never GLBs. Each scene is `Model`, plus `Body/Collision` (one `BoxShape3D`) for furniture, plus an optional `Text`. Small props on furniture and flat decor have no collision. Per-floor finishes are `surface_material_override` on the floor's own instance (floor 2's method) |
| `floor_04_supply_counter.md`, `floor_05_copy_prep.md` | The arched-shell conventions: prop children at scale 1.5, planters and arrows at scale 1, the `floor_planter` and `floor_arrow` scenes, the desk counter anchor for a display, single cream folders as shelf decor |
| Existing scene | `Flicker` already animates `Lamp00` (centre-back) and `RoomShellArched/Arched/Lights/ArchedLights_PictureLight_Glow`. The shell's `decor_arched_lights` (sconces and the picture light) is the room's ENV-04 fixture |

## Room measurements

From `tools/world/measure_room.gd -- 6` and `measure_objects.gd`. Units are metres; +Y is up, -Z is the back wall and +Z is toward the camera. The arched shell is the same as floors 4 and 5; the figures below were re-measured on floor 6.

| Item | Measurement |
| --- | --- |
| Floor | tiles x -7.14 to 7.14, z -5.24 to 4.44. Usable floor between the heater-cover line x ±6.60 (wall faces ±6.88), the back wainscot z -5.05 (back pilaster feet to z -4.92) and the open front edge z 4.44: about 13.2 × 9.4 m |
| Lift | left wall, opening z 0.10 to 1.70 (wall above the door from y 2.44), doors at x -7.0. Call plate x -6.88 to -6.82, z 1.95 to 2.15. It is the only entrance |
| Left-wall gaps | windows, not doors: rear z -3.87 to -1.53, front z 2.45 to 3.47. Heater covers x -6.85 to -6.60 under each |
| Left solid wall | z -5.20 to -3.87 (pilaster `Left08`, shaft z -4.71 to -4.29, face x -6.76), -1.50 to 0.10 (pilaster `Left07`, shaft z -1.06 to -0.64, face x -6.76), 1.70 to 2.42, 3.50 to 4.25 |
| Right-wall gaps | windows z 2.28 to 3.42, -1.57 to 1.17, -3.82 to -2.68, heater covers x 6.60 to 6.85 under each |
| Right solid wall | z -5.20 to -3.85 (pilaster -4.75 to -4.25), -2.65 to -1.60 (pilaster -2.38 to -1.88), 1.20 to 2.25 (pilaster 1.48 to 1.98), 3.45 to 4.25 |
| Back wall | solid from y 0 to 4.20; back windows start at y 4.39. Pilasters at x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35, 6.50 to 7.00 (shafts face z -4.96) |
| Back-wall decor | floor board x -2.21 to 2.21, y 1.44 to 4.32 ("FLOOR 6 · INVOICE CORNER", "ORDER OF OPERATIONS"); company sign above it; banner "LOBBY & ADMIN" x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; lobby emblem at (4.92, 3.0); sconces on the pilasters at about y 2.7 to 3.1 |
| Shell planters and living wall | none |
| Lighting | rainy dusk: lilac sky in the windows, warm lamps. `Lamp00` (0, 3.2, -2.9, range 6.5) and the picture light flicker; `Lamp01`-`04` stay steady |
| Preview camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. The whole floor is in view; the back wall shows up to about y 7 |

### Sight-line rule used for every tall piece

A piece hides a point behind it only when its top lies above the ray from the camera (y 18.99, z 9.9) to that point. Each tall piece was checked by that ray:

- **The invoice board** (2.80 m, front face z -3.52) hides the back wall only below y 1.36 between x ±0.95. The floor board starts at y 1.44, so it stays whole. At z -4.00 the board would cover its bottom 0.11 m, which is why it stands at z -3.85.
- **The checking desk** (1.35 m ledge at z -0.69) hides nothing of the board: the ray to the board's label (y 1.59) passes 4.2 m above the desk. The ray to a fee token's foot (y 0.93, z -1.40) passes the ledge at y 2.0, above its 1.32 top, so the tokens and tile behind the ledge are in view.
- **The clerk's chair** (1.20 m, behind the desk) is behind everything it could hide.
- **The filing cabinets** (1.68 m at z -4.10) hide the back wall below y 0.46; the banner and clock are at y 2.3 and above. **The shelf** (2.28 m at z -4.34) hides the wall below y 1.4, under the emblem.
- **The floor lamp** (2.12 m at z -0.40) stands at the front end of the chair row; its hidden strip runs back over the chair behind it, and no small prop or label is in it.
- **The emergency lights** face +Z (back wall) or +X (left wall), so all three are seen from the camera at x 0.

### Object sizes

Native sizes come from `measure_objects.gd` (width × height × depth). Prop children are placed at **scale 1.5**, as on floors 1, 2, 4 and 5. The exceptions are the base tile (scale 2.0), the planters, arrows and emergency lights (scale 1).

| Model | Native | Placed | Notes |
| --- | --- | --- | --- |
| `office_desk` | 1.46 × 0.90 × 0.74 (z -0.33 to 0.41) | 2.19 × 1.35 × 1.11 | raised ledge on +Z; `office_desk_counter_anchor` (0, 0.8825, 0.25) → ledge y 1.32, z +0.375; `office_desk_top_anchor` (0, 0.62, -0.05) → work top y 0.93 |
| `office_chair` | 0.57 × 0.80 × 0.52 (back on -Z) | 0.86 × 1.21 × 0.78 | `cloth_teal` seat |
| `visitor_chair` | 0.48 × 0.79 × 0.50 (back on -Z) | 0.72 × 1.18 × 0.75 | `cloth_terracotta` seat |
| `display_board` | 1.22 × 1.86 × 0.52 (z -0.30 to 0.22) | 1.83 × 2.80 × 0.78 | `board_green` face; label anchor (0, 1.06, 0.014) → y 1.59 |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32 | display faces +Z |
| `number_token` | 0.17 × 0.17 × 0.03 | fee token 0.26 × 0.26; base tile (scale 2.0) 0.34 × 0.34 | label anchor (0, 0.08, 0.018) on +Z; `kraft_body`, `kraft_dark`, `paper_warm` |
| `filing_cabinet` | 0.50 × 1.12 × 0.57 (z -0.27 to 0.30) | 0.75 × 1.68 × 0.85 | `paint_sage`, `paint_sage_dark` |
| `storage_shelf` | 1.06 × 1.52 × 0.41 | 1.59 × 2.28 × 0.61 | shelf anchors × 1.5: y 0.18, 0.67, 1.17, 1.66 |
| `side_table` | 0.42 × 0.42 × 0.42 | 0.62 × 0.62 × 0.62 | top anchor → y 0.60; `paint_sage_accent` |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.56 × 2.12 × 0.56 | `cloth_sage` shade |
| `rug` | 2.72 × 0.03 × 1.82 | 4.07 × 0.04 × 2.72 | flat, no collision; `cloth_sage` field, `paper_warm` border |
| `paper_stack` | 0.23 × 0.05 × 0.19 | 0.35 × 0.08 × 0.29 | invoice papers, decor |
| `file_folder` | 0.35 × 0.27 × 0.05 | 0.53 × 0.40 × 0.07 | upright, face +Z |
| `floor_planter` | 0.69 × 1.35 × 0.69 | scale 1 | collision 0.50 square |
| `floor_arrow` | 0.50 × 0.004 × 0.36 | scale 1 | tip toward -Z at 0°; -90° points +X |
| `emergency_light` | 0.37 × 0.31 × 0.135 (back at z 0, protrudes +Z) | scale 1 | wall fixture, `lens_amber` #f6d27a; fits the 0.42 m pilaster shafts |

## Top-down plan

One character is 0.25 m. Back wall at the top, camera at the bottom; x runs from -7.0 (left) to 7.0 (right). Zones are outlined with `:`.

```
################!#########################################  z -5.12
##  ::KKKKKK::                           :::SSSSSSS:::  ##  z -4.88
##  : KKKKKK :                           :  SSSSSSS  :  ##  z -4.62
#!  : KKKKKK :     ::::::::::::::::::::  :  SSSSSSS  :  ##  z -4.38
##  : KKKKKK :     :  TT BBBBBBBB TT  :  :~~~~~~~~~~~:  ##  z -4.12
##  :        :     :  TT BBBBBBBB TT  :  :~~~~~~~~~~~:  ##  z -3.88
wwh ::::::::::     :  TT BBBBBBBB TT  :  :~~~~~~~~~~~: hww  z -3.62
wwh:::::::::::::::::                  :  :~~~~~~~~~~~: hww  z -3.38
wwh                :                  :  :~~~VVV~~~~~: hww  z -3.12
wwh       >   >  > :                  :  :~~~VVV~~~~~: hww  z -2.88
wwh                :                  :  :~~~VVV~~~~~:  ##  z -2.62
wwh                :            cccc  :  :~~~ttt~~~~~:  ##  z -2.38
wwh    ^           :            cccc  :  :~~~ttt~~~~~:  ##  z -2.12
wwh                :            cccc  :  :~~~ttt~~~~~:  ##  z -1.88
wwh                :DDDDDDDDDDDDDDDDDD:  :~~~VVV~~~~~:  ##  z -1.62
##:                :DDfDffDDDDDDvDDDDD:  :~~~VVV~~~~~: hww  z -1.38
##:    ^           :DDDDDDDDDDDDDDDDDD:  :~~~VVV~~~~~: hww  z -1.12
#!:                :DDDDDDDnnnnDDDDDDD:  :~~~~~~~~~~~: hww  z -0.88
##:pp              :                  :  :~~~LLL~~~~~: hww  z -0.62
##:pp              :                  :  :~~~LLL~~~~~: hww  z -0.38
##:    ^           :                  :  :~~~LLL~~~~~: hww  z -0.12
EE:                :                  :  ::::::::::::: hww  z  0.12
EE:                :                  :                hww  z  0.38
EE:                :                  :                hww  z  0.62
EE:                :                  :                hww  z  0.88
EE:                :                  :                hww  z  1.12
EE:                :                  :                 ##  z  1.38
EE:                :    ==========    :                 ##  z  1.62
##:                :    =QQ====QQ=    :                 ##  z  1.88
##::::::::::::::::::    =QQ=uu=QQ=    :                 ##  z  2.12
##                 :    =QQ=uu=QQ=    :                hww  z  2.38
wwh                :    ==========    :                hww  z  2.62
wwh                :    ==========    :                hww  z  2.88
wwh                :    ==========    :                hww  z  3.12
wwh                ::::::::::::::::::::                hww  z  3.38
##                                               LL     ##  z  3.62
##  pp                                           LL pp  ##  z  3.88
##  pp                                           LL pp  ##  z  4.12
##                                                      ##  z  4.38
```

| Mark | Meaning |
| --- | --- |
| `#` `w` `h` `E` | wall, window, heater cover, lift opening (left wall, z 0.10 to 1.70) |
| `B` | the invoice board (UI-01), on the centre line under the floor board, under the flickering `Lamp00` |
| `T` | the two side tables framing the board, each with a stack of invoices |
| `D` `n` | the checking desk, two walnut `office_desk`s end to end (FUR-01); the TOTAL display (UI-02) on the centre of the ledge |
| `f` `v` | the three fee tokens (PRP-01) on the left of the work top; the base-value tile (PRP-01, navy) on the right (the 0.25 m grid shows the tokens unevenly; they are 0.40 m apart) |
| `c` | the clerk's office chair (FUR-02, slate seat), behind the desk's right half |
| `K` | two navy filing cabinets under the banner and clock |
| `S` | storage shelf under the emblem |
| `~` `V` `t` `L` | client corner: slate rug, two visitor chairs (FUR-02) facing the desk, side table, slate floor lamp |
| `p` `L` | planters: beside the lift, front-left, front-right; `L` at the front right is `FrontLamp` |
| `=` `Q` `u` | client queue in front of the ledge: charcoal runner rug, two visitor chairs (FUR-02) facing the desk, side table between them |
| `^` `>` | the six amber floor arrows of the emergency-lit route |
| `!` | the three emergency lights (OBS-04): `Left07` pilaster, `Left08` pilaster, back pilaster at x -3.10 |

## Zones

| Zone | Job | Anchor | Contents | Extent (x, z) |
| --- | --- | --- | --- | --- |
| 1 Arrival and emergency route | where the player steps out of the lift and follows the lit route round to the clerk's aisle | the lift door and the lit route | lift landing (kept clear), lift planter, arrows 1-6, emergency lights 1 and 2 on the left wall | x -6.60 to -2.50, z -3.30 to 2.00 |
| 2 Invoice files | where checked invoices are filed; marks the route's turn | the two filing cabinets | cabinets, a paper stack and a folder on top, emergency light 3 just east of it on the back pilaster | x -6.10 to -3.90, z -4.95 to -3.70 |
| 3 Invoice station | the focal point: read the invoice, set fees then the base, read TOTAL; clients queue in front of the ledge for their total | the invoice board and the checking desk on the centre line | board, two side tables with invoices, two walnut desks, TOTAL, three fee tokens, base tile, folder, clerk's chair; the client queue (runner rug, two visitor chairs facing the desk, side table) south of the direct route | x -2.35 to 2.35, z -4.45 to 3.30 (the open strip z -0.55 to 1.39 is the direct route, not furnished) |
| 4 Client corner | where clients wait for their total; the right-hand counterweight to the route | the slate rug and the shelf | rug, two visitor chairs facing the desk, side table with papers, slate floor lamp, shelf with two folders and a paper stack | x 3.15 to 6.05, z -4.95 to 0.00 |

The front-left and front-right planters and `FrontLamp` frame the front floor. They belong to no zone. Apart from the client queue (2.72 × 1.82 m on the centre line) the front band (z 0 to 4.4, about 13 × 4 m) stays clear: about 53 m², over a third of the floor.

## Layout

Every group is a `Node3D` under `Props`, at **scale 1**, and group positions are world positions. Children carry their own scale. "Local" is the child's position inside its group; because the groups are at scale 1, local offsets are world offsets. Turns are about Y, and +Z faces the camera. A positive turn is counter-clockwise seen from above; 90° turns a piece's +Z toward +X.

| Group (origin) | Piece | Scene or model | Asset ID | Purpose | Local | World footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `InvoiceBoard` (0, 0, -3.85) | `Board` | `display_board.tscn`, `Text` "INVOICE", scale 1.5, face overridden navy | UI-01 | the invoice board; the puzzle writes the invoice lines in Godot text | (0, 0, 0) | x -0.91 to 0.91, z -4.30 to -3.52 (0.62 off the wainscot) | 0° | +Z | yes |
| | `SideTableLeft`, `SideTableRight` | `side_table.tscn`, scale 1.5, top overridden walnut | decor | frame the board symmetrically (R2, R4) | (-1.55, 0, -0.05), (1.55, 0, -0.05) | x -1.86 to -1.24 and 1.24 to 1.86, z -4.21 to -3.59 (0.33 from the board) | 0° | - | yes |
| | `InvoicesIn`, `InvoicesOut` | `paper_stack.tscn`, scale 1.5 | decor | invoices waiting and checked | (-1.55, 0.60, -0.05), (1.55, 0.60, -0.05) | on the side tables | 0° | - | no |
| `CheckingDesk` (0, 0, -1.30) | `DeskLeft`, `DeskRight` | `office_desk.tscn`, scale 1.5, walnut finish | FUR-01 | the checking desk; the ledge and TOTAL face the clients, the work top faces the clerk's aisle | (-1.10, 0, 0), (1.10, 0, 0) | x -2.19 to -0.01 and 0.01 to 2.19, z -1.80 to -0.69 | 0° | ledge +Z | yes |
| | `TotalCounter` | `numeric_counter.tscn`, `Text` "0", scale 1.5; this floor's `Text` override: `font_size` 76, `modulate` (1, 0.89, 0.42), `outline_size` 6, `outline_modulate` (1, 0.96, 0.8) | UI-02 | TOTAL for C1-C4, on the centre line on the ledge's counter anchor | (0, 1.32, 0.375) | (0, 1.32, -0.925); x -0.43 to 0.43 | 0° | +Z | no |
| | `FeeToken1`-`3` | `number_token.tscn`, `Text` "", scale 1.5 | PRP-01 | the repeated fee (three copies at most) | (-1.60, 0.93, -0.10), (-1.20, 0.93, -0.10), (-0.80, 0.93, -0.10) | z -1.40; 0.40 apart, 0.14 gaps | 0° | +Z | no |
| | `BaseTile` | `number_token.tscn`, `Text` "", scale 2.0, body navy | PRP-01 | the single base, starting or extra value | (0.80, 0.93, -0.10) | (0.80, 0.93, -1.40); x 0.63 to 0.97 | 0° | +Z | no |
| | `DeskFolder` | `file_folder.tscn`, scale 1.5, cover cream | decor | the desk's item (R4) | (1.80, 0.93, -0.15) | x 1.54 to 2.06, z -1.45 | 0° | +Z | no |
| | `ClerkChair` | `office_chair.tscn`, scale 1.5, slate seat | FUR-02 | the clerk's chair, pushed in behind `DeskRight`, clear of the tokens | (1.20, 0, -0.90) | x 0.77 to 1.63, z -2.62 to -1.84 (0.04 off the desk); 0.90 m aisle behind it to the board | 0° | +Z (toward the desk) | yes |
| `InvoiceFiles` (-5.00, 0, -4.55) | `CabinetLeft`, `CabinetRight` | `filing_cabinet.tscn`, scale 1.5, navy paint | decor | invoice files against the back wall, under the banner and clock | (-0.40, 0, 0), (0.40, 0, 0) | x -5.77 to -5.03 and -4.97 to -4.23, z -4.95 to -4.10 (0.10 off the wainscot, 0.05 apart) | 0° | +Z | yes |
| | `CabinetPapers` | `paper_stack.tscn`, scale 1.5 | decor | papers on the left cabinet | (-0.40, 1.66, 0.05) | on top | 0° | - | no |
| | `CabinetFolder` | `file_folder.tscn`, scale 1.5, cover cream | decor | a folder on the right cabinet | (0.40, 1.66, 0.05) | on top | 0° | +Z | no |
| `ClientCorner` (4.40, 0, -2.10) | `Rug` | `rug.tscn`, scale 1.5, slate field | decor | anchors the waiting group (accent 1) | (0.20, 0, 0) | x 3.24 to 5.96, z -4.14 to -0.06 | 90° | - | no |
| | `ChairBack`, `ChairFront` | `visitor_chair.tscn`, scale 1.5, charcoal seat | FUR-02 | clients waiting, facing the desk | (0, 0, -0.75), (0, 0, 0.75) | x 4.06 to 4.81; z -3.21 to -2.49 and -1.71 to -0.99; 0.45 m leg room clear in front (x 3.61 to 4.06) | -90° | -X | yes |
| | `SideTable` | `side_table.tscn`, scale 1.5, top walnut | decor | between the chairs (R4) | (0, 0, 0) | x 4.09 to 4.71, z -2.41 to -1.79 (0.08 from each chair) | 0° | - | yes |
| | `SidePapers` | `paper_stack.tscn`, scale 1.5 | decor | a client's invoice | (0, 0.60, 0) | on the table | 0° | - | no |
| | `FloorLamp` | `floor_lamp.tscn`, scale 1.5, slate shade | decor | the lamp at the row's front end (accent 2) | (0, 0, 1.70) | x 4.12 to 4.68, z -0.68 to -0.12 (0.31 from `ChairFront`) | 0° | - | yes |
| | `Shelf` | `storage_shelf.tscn`, scale 1.5 | decor | paid-invoice shelf under the emblem | (0.20, 0, -2.55) | (4.60, 0, -4.65); x 3.81 to 5.39, z -4.96 to -4.34 (0.09 off the wainscot) | 0° | +Z | yes |
| | `ShelfFolder1`, `ShelfFolder2` | `file_folder.tscn`, scale 1.5, cover cream | decor | files on the third shelf | (-0.10, 1.17, -2.55), (0.50, 1.17, -2.55) | world x 4.30 and 4.90; x 4.04 to 4.56 and 4.64 to 5.16 | 0° | +Z | no |
| | `ShelfPapers` | `paper_stack.tscn`, scale 1.5 | decor | papers on the second shelf | (0.20, 0.67, -2.55) | (4.60, 0.67, -4.65) | 0° | - | no |
| `Planters` (0, 0, 0) | `PlanterLift`, `PlanterFrontLeft`, `PlanterFrontRight` | `floor_planter.tscn`, scale 1 | decor | frame the lift's north side and the open front floor | (-6.15, 0, -0.55), (-6.10, 0, 3.90), (6.10, 0, 3.90) | collision x -6.40 to -5.90, z -0.80 to -0.30 (foliage clear of the lift opening at z 0.10); x ∓6.35 to ∓5.85, z 3.65 to 4.15 | 0° | - | yes |
| | `FrontLamp` | `floor_lamp.tscn`, scale 1.5, slate shade | decor | front-right weight for R6 (accent 4), beside `PlanterFrontRight` | (5.20, 0, 3.90) (critic round 2, from 5.40) | x 4.92 to 5.48, z 3.62 to 4.18 (0.37 from the planter, so the two read as separate pieces) | 0° | - | yes |
| `ClientQueue` (0, 0, 2.20) (critic round 2, R6) | `QueueRug` | `rug.tscn`, scale 1, field overridden charcoal | decor | anchors the queue in front of the ledge; on the centre line under TOTAL | (0, 0, 0.10) | x -1.36 to 1.36, z 1.39 to 3.21 (0.39 south of the direct route's z 1.0 edge) | 0° | - | no |
| | `QueueChairLeft`, `QueueChairRight` | `visitor_chair.tscn`, scale 1.5, charcoal seat | FUR-02 | clients queuing for their total, facing the desk and TOTAL | (-0.76, 0, 0), (0.76, 0, 0) (as built; ±0.55 ran 0.12 m into the table) | x -1.12 to -0.40 and 0.40 to 1.12 (0.24 inside the rug edges), z 1.86 to 2.61; leg room z 1.41 to 1.86 kept on the rug; 2.55 m from the desk front | 180° | -Z | yes |
| | `QueueTable` | `side_table.tscn`, scale 1.5, top walnut | decor | between the queue chairs (R4) | (0, 0, 0) | x -0.31 to 0.31, z 1.89 to 2.51 (0.085 from each chair) | 0° | - | yes |
| | `QueuePapers` | `paper_stack.tscn`, scale 1.5 | decor | a client's invoice waiting to be checked | (0, 0.60, 0) | on the table | 0° | - | no |
| `Obstacle` (0, 0, 0) | `EmergencyLight1` | `emergency_light.tscn` (new), scale 1, plus a floor-owned `Glow` | OBS-04 | the route's first light, beside the lift, on the `Left07` pilaster | (-6.76, 2.00, -0.85) | protrudes to x -6.63 | 90° | +X | no |
| | `EmergencyLight2` | as above | OBS-04 | where the route runs north past the rear window, on the `Left08` pilaster | (-6.76, 2.00, -4.50) | protrudes to x -6.63 | 90° | +X | no |
| | `EmergencyLight3` | as above | OBS-04 | where the route turns into the clerk's aisle, on the back pilaster beside the board, below its sconce | (-3.10, 2.00, -4.96) | protrudes to z -4.83 | 0° | +Z | no |
| | `RouteArrow1`-`3` | `floor_arrow.tscn`, scale 1, fill amber | decor | the route north from the lift | (-5.40, 0.01, -0.20), (-5.40, 0.01, -1.20), (-5.40, 0.01, -2.20) | x -5.65 to -5.15; 0.25 from the lift planter | 0° | tip -Z | no |
| | `RouteArrow4`-`6` | as above | decor | the route east into the aisle | (-4.60, 0.01, -3.00), (-3.70, 0.01, -3.00), (-2.80, 0.01, -3.00) | z -3.18 to -2.82; the last tip 0.36 short of the desk's end line | -90° | tip +X | no |

Each `Glow` is an `OmniLight3D` child of its emergency-light instance at local (0, 0.15, 0.25): colour #f5a53c, Color(0.96, 0.65, 0.24) (critic round 2, shifted toward amber from #f6d27a), energy 3.0, range 4.0, no shadow, steady. At y 2.15 a 4.0 m range reaches about 3.4 m of floor round each fixture, so every arrow is lit (see Routes). It is lighting only, like floor 5's `CopierGlow`, and must not be added to `Flicker`.

`FloorObjectConfig.interactive_objects` (add the node as on floor 5): `Props/InvoiceBoard/Board`, `Props/CheckingDesk/TotalCounter`, `Props/CheckingDesk/FeeToken1`-`3` and `Props/CheckingDesk/BaseTile`. Decor, the chairs (including the queue chairs), the obstacle lights and arrows, and the planters are not interactive.

## Routes and clearances

| Check | Result |
| --- | --- |
| Lift landing | x -6.60 to -5.20, z 0.10 to 1.70 has nothing on it |
| Emergency route | 1.0 m between the heater covers (x -6.60) and the arrows' east edge at x -5.15 is open floor; the east leg runs 0.92 m clear of the cabinet fronts (z -4.10) on one side and has open floor to the desk (z -1.80) on the other |
| Route lighting | floor distance from each arrow to its nearest fixture (the fixture's floor point is 0.25 m out from its wall): arrows 1-3 to light 1: 1.29, 1.16, 1.75 m; arrow 4 to light 2: 2.43 m; arrows 5-6 to light 3: 1.81, 1.74 m. All inside the 3.4 m lit radius |
| Clerk's aisle | 1.72 m between the board (z -3.52) and the desk (z -1.80), left of the chair (x -2.19 to 0.77). The 0.90 m strip behind the chair is not counted as a walkway |
| Desk to client queue | 2.55 m from the desk front (z -0.69) to the queue chairs (z 1.86); the lift-to-desk route along z 0 to 1 is untouched (the queue rug starts at z 1.39) and the walk from the lift to the queue's left end is 4.4 m of open floor |
| Queue sight line | the camera ray to TOTAL (0, 1.32, -0.925) passes about 7 m above the queue chairs' back edge (z 2.61, top y 1.18), and the ray to the desk front about 6 m above them, so the queue hides neither |
| Desk to client corner | 1.80 m between the desk's right end (x 2.19) and the visitor chairs (x 4.06) |
| Direct route | lift to the desk's front along z 0 to 1 is open; it reaches the clerk's aisle round the desk's right end, under the flickering lamp, which is why the lit route is marked |
| Groups apart | board group to cabinets 2.4 m; board group to shelf 2.35 m; desk to rug 1.05 m; queue rug to client corner rug 1.88 m; queue to `FrontLamp` 3.56 m; all over 0.4 m |
| Walls | free-standing pieces at least 0.3 m off the walls (board 0.62 m); pieces against the back wall 0.09-0.10 m off the wainscot |

## Finishes

Per-instance `surface_material_override`, floor 2's method (Editable Children on the instance and its `Model`), with the floor's own `StandardMaterial3D` sub-resources. Never change the shared scenes.

| Piece | Surface (material) | New material | Why |
| --- | --- | --- | --- |
| `DeskLeft`, `DeskRight` | `wood_warm` | `wood_walnut` #6b4630 | the row's "darker desk finish" |
| `DeskLeft`, `DeskRight` | `kraft_body` | `kraft_walnut` #7a5638 | keeps the drawer fronts in step with the darker wood |
| `SideTableLeft`, `SideTableRight`, `SideTable`, `QueueTable` | `paint_sage_accent` | `wood_walnut` #6b4630 | matches the desk; sage is off-theme |
| `Board` | `board_green` | `board_navy` #2c3a4e | formal dark blue; tells the invoice board from the shell's green floor board. The scene's `Text` is already light (modulate 0.91, 0.94, 0.90), so it reads on navy |
| `BaseTile` | `kraft_body` | `board_navy` #2c3a4e | the tile reads as a different kind of value from the kraft fee tokens; its cream face and ink number stay |
| `CabinetLeft`, `CabinetRight` | `paint_sage`, `paint_sage_dark` | `paint_navy` #3f4f66, `paint_navy_dark` #2f3b4d | theme blue; dark enough to stand out from the grey tiles |
| `ClerkChair` | `cloth_teal` | `cloth_slate` Color(0.31, 0.46, 0.61) | accent 1; teal means information |
| `Rug` | `cloth_sage` (field) | `cloth_slate` Color(0.31, 0.46, 0.61) | accent 2; the cream border keeps its edge readable on the grey tiles |
| `FloorLamp`, `FrontLamp` | `cloth_sage` (shade) | `cloth_slate` Color(0.31, 0.46, 0.61) | accents 3 and 4. Samples at hue 213-216°, saturation 0.34-0.39 in the camera render (slate); #647c95 read grey, (0.37, 0.47, 0.60) grey-lavender (231°, 0.18), (0.25, 0.45, 0.64) royal blue (0.51) |
| `ChairBack`, `ChairFront`, `QueueChairLeft`, `QueueChairRight` | `cloth_terracotta` | `cloth_charcoal` #4c535c | theme grey |
| `QueueRug` | `cloth_sage` (field) | `cloth_charcoal` #4c535c | theme grey, not the slate accent, so the accent count stays at four; the cream border keeps its edge on the grey tiles |
| `DeskFolder`, `CabinetFolder`, `ShelfFolder1`-`2` | `file_folder_body` 0 `kraft_dark` (back cover) and 3 `kraft_body` (front cover) | `paper_warm` #f4ecd8 | as on floor 5, both covers cream so they read as files |
| `RouteArrow1`-`6` | fill | `arrow_amber` #e0b04a | matches the emergency lens; yellow means attention |

The fee tokens keep their kraft body, cream face and ink `Text` (Fredoka). The puzzle code writes all values: the board's invoice lines, the token and tile numbers, and TOTAL.

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four zones, each with one job and an anchor (lift and route, cabinets, board and desk, rug and shelf); the client queue belongs to zone 3, separated from the desk by the open direct route, with clear floor between all groups | 4 |
| R2 Focal point | Board, TOTAL and the desk's middle all on x 0, under the floor board; the board is framed by two matching side tables. Nothing tall stands between it and the camera | 5 |
| R3 Alignment | Every piece square to the walls, on the 0.05 m grid except the TOTAL's anchor-derived z, turns 0°, 90° and -90°; tokens evenly 0.40 m apart; cabinets, shelf and side tables share centre lines | 5 |
| R4 Groupings | Board with side tables and invoices; desk with its chair and a folder; chairs with rug, side table and lamp; cabinets with papers | 5 |
| R5 Clearance | Walkways 0.90 to 1.80 m; groups at least 1.0 m apart; free-standing pieces at least 0.3 m off walls; wall pieces 0.09 to 0.10 m off; chair leg room kept | 4 |
| R6 Balance | Tall pieces spread: cabinets back-left, board centre, shelf back-right, lamp right-middle, planters left-middle and front corners, and `FrontLamp` beside the front-right planter. The low client queue on the centre line (z 1.39 to 3.21) puts weight into the front band that was bare tiles in round 1, without raising anything tall in front of the focal point. The left's open route is weighted by the cabinets, the lift planter and the lit pilasters against the right's client corner | 4 (3 in round 1: the front 45% of the view was bare) |
| R7 Restraint | Decor per zone: 1: the lift planter (the arrows are floor markings); 2: two; 3: three on the board and desk, plus the queue's rug, table and papers (the queue reads as its own small group); 4: four. Outside the queue the front band is clear (about 53 m², over a third of the 124 m² floor). No decor is a token or tile | 4 |
| R8 Palette | Walnut, navy, cream paper, brass and slate on grey tiles and pale blue-grey walls; slate-blue accent four times (chair, rug, two lamp shades; the two lamps read as one repeated element). Amber is reserved for the emergency lens and arrows (attention) | 4 |
| R9 Storytelling | A board, a dark desk with a TOTAL turned to clients queuing at the ledge and waiting in the corner, files and invoices: an accounts counter. The obstacle sits where the guide puts it, a flickering lamp over the board, with a plausible lit exit route of wall fixtures from the lift | 4 |
| R10 Readability | Board text, TOTAL, tokens and tile all in view by ray check; the floor board stays whole (board at z -3.85); banner, clock, emblem and the three emergency lights visible | 4 |

## Missing

### Models (environment-artist)

None required. Every piece reuses an existing model.

Optional, only if the room-critic finds the base tile reads as "a big token": `value_tile.glb`, a PRP-01 geometry variant. Purpose: the base-value tile. Size 0.30 × 0.30 × 0.04 m, lying almost flat on a 15° easel lip so its number faces the camera. Materials: a navy board body, a `paper_warm` face, a `brass` rim and an `ink_outline` edge, from the art direction's paper and brass set. Silhouette: a square plaque with a small brass easel foot at the back, clearly flatter and wider than the upright `number_token`. Label anchor at the face centre on +Z.

### Object scenes (set-dresser)

| Scene | Build |
| --- | --- |
| `emergency_light.tscn` | `Model` (`emergency_light.glb`) only, with no `Body` (it is a wall fixture above head height) and no `Text`. Faces +Z, back at z 0. Add it to `features/world/scenes/objects/objects.txt` and the asset guide's "Object scenes" table (OBS-04, +Z) |

### Materials

The floor-owned materials in Finishes: `wood_walnut`, `kraft_walnut`, `board_navy`, `paint_navy`, `paint_navy_dark`, `cloth_slate`, `cloth_charcoal`, `arrow_amber`. `cloth_slate` is set to Color(0.31, 0.46, 0.61) as built: it samples at hue 213-216°, saturation 0.34-0.39 in the camera render, so the rug reads slate, neither grey (#647c95), grey-lavender (0.37, 0.47, 0.60) nor royal blue (0.25, 0.45, 0.64).

## Decisions and open questions

| Question | Conflict or gap | Recommendation |
| --- | --- | --- |
| Which board is the "invoice board" | The shell's floor board carries the floor title and concept; the challenge needs a board the puzzle writes the invoice on | A free-standing `display_board` (UI-01) under the floor board, inside the existing flicker. Measured so it does not cover the floor board |
| Base-value tile count | The guide says "tiles" (plural), but each challenge adds one value | One tile, retexted per challenge, by the floor-5 rule "largest count any challenge needs". If the puzzle needs all four values visible at once, add `BaseTile2`-`4` at x 1.15, 1.50 and 1.85 and drop `DeskFolder` |
| Base tile model | There is no tile model; only `number_token` (PRP-01) | Reuse `number_token` at scale 2.0 with a navy body. Commission `value_tile.glb` (above) only if review finds it unclear |
| ENV-04 | No separate ceiling fixture model | Treat the shell's `decor_arched_lights` (picture light and sconces) plus `Lamp00` as ENV-04; the existing `Flicker` already drives them |
| Where the tokens go during a challenge | The guides name no drop spots and the row has no trays | Tokens and tile start and stay on the desk's work top; the puzzle code shows values. Do not add trays or slots |
| Does the lit route block anything | The obstacle is lighting only; the direct route stays physically open | Keep it so. The guide asks for a lit route, not a blocked one; adding barriers would be a new mechanic |
| Emergency light glow | OBS-04 brightness is "Godot controlled" | A steady floor-owned `Glow` per fixture (range 4.0), outside `Flicker`. Range sets how far the pool reaches and energy how bright it is: built at energy 3.0 so the pools read at dusk; keep range at 4.0 or more so every arrow stays lit |
| R6 front weight | Round 1 had everything except the front planters behind z 0, and the room-critic's re-score kept R6 at 3: the bottom ~45% of the camera view was bare tiles and `FrontLamp` added little. The critic offered (a) moving the board, desk and client corner forward about 0.5 m, or (b) one low, story-fitting front piece | **Chosen: (b)**, the `ClientQueue` at (0, 0, 2.20): a charcoal runner rug, two visitor chairs facing TOTAL and a side table with papers. It tells the story (clients queue for their total), adds weight low and on the centre line, and moves nothing that already works. (a) was rejected: it shortens the 1.72 m clerk's aisle or pushes the desk into the z 0 to 1 direct route, and it moves the route arrows' turn and the board's measured sight line. `FrontLamp` moves to x 5.20 so it reads apart from the planter. If R6 is still under 4, widen the queue to three chairs at x -0.85, 0 and 0.85 (0.13 m gaps) with the table moved to x 1.75 (0.23 m from the right chair, just past the rug edge) rather than moving the station |
| `FloorObjectConfig` | Floor 6 has no `FloorObjectConfig` node yet | The set-dresser adds it with the list in Layout, as floor 5 has |
