# Floor 5: Copy Prep, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_05_copy_prep.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`), `lighting_midday.tscn` (`LightingMidday`: rainy noon, rain in the windows under a silver-blue overcast sky, soft diffuse light with no hard window patches, warm lamps), plus a floor `CopierGlow` node (static scan-glass glow, `copier_glow.gdshader`, and a small spill light on the photocopier), `PreviewCamera` (keep as is). No `Flicker` on this floor |
| Theme | `features/world/resources/office/themes/floor_05_copy_prep.tres` (walls paper white #f7f4eb, honey and kraft checker tiles #a8916c / #80613f, grout #5a4934, trim ochre #d5b75f) |
| Concept | "A copy-prep packing line": printed form bundles wait on the forms table, are packed in equal groups into three labelled boxes and five trays at the packing table, and the TOTAL display on the table shows the product. A stuck trolley sits beside the lift and narrows the direct lane to the forms table |
| Status | Approved and built. Fix round 1 (after the room-critic's 3.7): R8 rug colour, R6 right-wall planter, R10 tray finish, plus the optional rug, shelf and folder changes. See "Fix round 1" |
| Test | `features/world/tests/unit/objects/test_floor_05_props.gd` (to be written by the set-dresser, like floors 1, 2 and 4) |

## Story

A bright copy-prep room where printed form bundles are taken from the forms table, packed in equal groups into labelled boxes and trays at the central packing table, and counted on its TOTAL display.

**Accent colour:** ochre #d5b75f, the theme's `theme_trim`. It appears three times: the floor arrows of the open walkway, the rug under the packing line, and the floor lamp's shade at the forms table. The art direction reserves yellow for attention, and every use here marks where to go or where to work. All three start at the theme ochre; the set-dresser checks that the floor-lying arrows and rug keep their contrast against the honey and kraft checker tiles in the afternoon light (see Finishes).

There are no other colours to add. The room's paper and cardboard tones come from the furniture and the puzzle props themselves: cream paper, kraft, warm wood and brass.

## Challenge walkthrough

Each step of the floor-5 challenges as the player does it, and the physical spot it uses. This is interior layout only. Moving props and showing values belong to the puzzle code, which is not part of this spec.

| Step | Guide text | Prop | World position | Start state |
| --- | --- | --- | --- | --- |
| obstacle | "A stuck trolley narrows the route. Go around by the open walkway." | `Obstacle/Trolley` (OBS-02), parked crosswise and slightly askew just north of the lift landing, on the direct line from the lift to the forms table. The wall-side lane past it is about 0.5 m. Five ochre floor arrows mark the open walkway round its east end | trolley x -6.23 to -4.63, z -1.07 to -0.03 | always in place |
| C1 `boxes = 3`, `forms_per_box = 4` | "The guide points to the boxes and bundles. Make three groups of four forms" | `FormsTable/Form1`-`12` (PRP-02 form bundles) on the forms table; `PackingStation/BoxA`, `BoxB`, `BoxC` (OBS-01 boxes, open, labelled A B C) on the floor in front of the packing table; the product on `PackingStation/TotalCounter` (UI-02) | forms (-6.20 and -5.60, 0.93, -3.70 to -1.70); boxes (-1.2, 0, -0.10), (0, 0, -0.10), (1.2, 0, -0.10); counter (0, 0.93, -2.40) | boxes empty, counter "0" |
| C2 `boxes = 2`, `forms_per_box = 5` | "Make two groups of five forms" | `BoxA` and `BoxB`, ten of the twelve forms | as C1 | empty |
| C3 `stacks = 4`, `forms_per_stack = 3` | "Arrange four stacks with three forms in each stack" | `PackingStation/Tray1`-`4` (PRP-02) on the packing table; each stack is three bundles in one tray | trays (-1.8, -0.9, 0, 0.9; y 0.93; z -1.80) | trays empty |
| C4 `trays = 5`, `items_per_tray = 2` | "Arrange the five trays and two items per tray" | `Tray1`-`5`; `ItemsTable/Item1`-`10` (PRP-01 parcel tokens) on the items table | items (5.65 and 6.15, 0.93, -3.50 to -1.90) | trays empty |

The packing station is symmetric on the room's centre line: TOTAL in the middle at the back of the table, the five trays in a row along the table's front edge, and the three boxes in a row on the floor 0.9 m in front of it, leaving a standing strip between the two so every tray and the TOTAL display are within reach. The two supply tables mirror each other on the left and right walls, forms on the left and items on the right.

**Counts.** Each counted prop has the largest count any challenge needs: 3 boxes (C1), 12 form bundles (C1 and C3), 5 trays (C4) and 10 items (C4). No decor on this floor is a paper stack, a tray or a cardboard box. That includes the trolley's built-in load, which is hidden (see Finishes).

## Sources

| Source | What it requires |
| --- | --- |
| `floor-asset-guide.md`, floor 5 row | Theme "bright work area with paper and cardboard tones". ENV-01 (shell), FUR-03 (work table), OBS-01 (boxes), PRP-01 (items), PRP-02 (form bundles and trays), UI-02 (total display). Instance variant: reuse OBS-01 boxes and PRP-02 form bundles in groups. No chair model. C1 and C2 boxes and forms; C3 stacks and forms; C4 trays and items. Obstacle: OBS-02 trolley beside the walkway |
| `floor-challenge-guide.md`, Floor 5 | Objective: calculate forms packed across boxes. Concept: multiplication. Props: form bundles, labelled boxes, total display. Obstacle: a stuck trolley narrows the route; go around by the open walkway. C1-C4 as in the walkthrough |
| `interior-style-guide.md` | R1-R10. Decor kit: rug, low and side tables, floor lamp, paper, boxes, shelves and cabinets against walls. On this floor paper and boxes are puzzle props, so the kit's paper and box decor is not used |
| `floor-asset-guide.md`, "Object scenes" | Floors place object scenes, never GLBs. Each scene is `Model`, plus `Body/Collision` (one `BoxShape3D`) for furniture, plus an optional `Text`. Small props on furniture and flat decor have no collision |
| `floor_04_supply_counter.md` | The new `floor_planter` and `office_pier` models (for floors 3-8) and the new object scenes `work_table`, `parcel_token`, `file_folder`, `floor_planter`, `office_pier`, which floor 5 reuses unchanged |
| User request (via the coordinator) | Add decor such as planters and pillars that suits this floor's theme, and give every obstacle, furniture piece and blocking decor piece a collision box |

## Room measurements

From `tools/world/measure_room.gd -- 5` and `measure_objects.gd`. Units are metres; +Y is up, -Z is the back wall and +Z is toward the camera. The arched shell is the same as floor 4's, and every figure below was re-measured on floor 5.

| Item | Measurement |
| --- | --- |
| Floor | tiles x -7.14 to 7.14, z -5.24 to 4.44. Usable floor between the heater-cover line x ±6.60 (wainscot ±6.85), the back wainscot z -5.05 (back pilaster feet to z -4.92) and the open front edge z 4.44: about 13.2 × 9.4 m |
| Lift | left wall, opening z 0.10 to 1.70 (threshold x -7.15 to -6.81), doors at x -7.0. Call plate x -6.88 to -6.82, z 1.95 to 2.15, y 1.02 to 1.38 |
| Left-wall gaps | windows, not doors: rear z -3.87 to -1.53 (glass from y 1.14), front z 2.45 to 3.47. Heater covers x -6.85 to -6.60 at z -3.84 to -1.56 and 2.48 to 3.44 |
| Left solid wall | z -5.20 to -3.87, -1.50 to 0.10 (pilaster `Left07` z -1.10 to -0.60, face x -6.72), 1.70 to 2.42, 3.50 to 4.25 |
| Right-wall gaps | windows: z 2.28 to 3.42, -1.57 to 1.17 and -3.82 to -2.68. Heater covers x 6.60 to 6.85 at z 2.31 to 3.39, -1.54 to 1.14 and -3.79 to -2.71 |
| Right solid wall | z -5.20 to -3.85 (pilaster -4.75 to -4.25), -2.65 to -1.60 (pilaster -2.38 to -1.88), 1.20 to 2.25 (pilaster 1.48 to 1.98), 3.45 to 4.25 |
| Back wall | solid from y 0 to 4.20; back windows (x -5.84 to -4.00 and 4.00 to 5.84) start at y 4.39. Pilasters at x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35, 6.50 to 7.00 |
| Back-wall decor | floor board x -2.21 to 2.21, y 1.44 to 4.32 ("FLOOR 5 · COPY PREP", "MULTIPLICATION"); company sign above it; department banner "LOBBY & ADMIN" x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; lobby emblem x 4.20 to 5.64, y 2.28 to 3.72; back corner sconces about x ±6.25 to ±6.51, z -4.63 to -4.37, y 2.69 to 3.07 |
| Shell planters and living wall | none (the arched shell has neither) |
| Lighting | rainy overcast noon: soft diffuse light, warm lamps and no hard sun patches; the photocopier at back-left carries a soft static scan-glass glow. The floor-lying accent pieces must keep their contrast against the honey and kraft tiles in and out of the sun |
| Preview camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. The whole floor is in view; the back wall shows up to about y 7 |

### Sight-line rule used for every tall piece

From this camera, a piece of height h hides the floor behind it for about h / 1.5 m. It hides a point behind it only when its top lies above the ray from the camera to that point. Hidden strips also widen outward (away from x 0) as they recede. Every tall piece below was checked by that ray:

- **The two piers** (4.29 m, at x ±3.15, z -2.10) hide only the floor and wall behind them, below about y 1.1 at the back wall, between |x| 3.4 and 4.2. The copier and the shelf are centred at x -5.00 and 5.00 (under the banner and the emblem), so the copier starts at x -4.40 and the right shelf at 4.21, both clear of the strip. The supply tables, the forms, the items, the TOTAL counter, the banner, clock, emblem and sconces stay in view.
- **The packing table** (0.96 m) hides 0.64 m of empty floor behind it.
- **The TOTAL counter** (top y 1.49) projects below the floor of the back wall, so it hides nothing.
- **The trolley** (1.41 m) leaves the forms table's south end visible: the ray to the nearest form bundle clears the trolley top by 0.5 m.
- **The lamp, the copier and the shelf** at the back wall hide the wall only below about y 1.0 to 1.4.

### Object sizes

Native sizes come from `measure_objects.gd` (width × height × depth). Prop children are placed at **scale 1.5**, as on floors 1, 2 and 4, so the second column is what stands in the room. The exceptions are the planters and piers (built to size, scale 1), the floor arrows (scale 1), and the C4 items (scale 1, so that two fit side by side in a tray).

| Model | Native | Placed | Notes |
| --- | --- | --- | --- |
| `work_table` | 1.62 × 0.64 × 0.82 | 2.43 × 0.96 × 1.23 | top anchor y 0.62, so the top is at y 0.93; a lower shelf at y 0.205 (left empty) |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32 | display faces +Z |
| `paper_tray` | 0.33 × 0.08 × 0.27 | 0.50 × 0.12 × 0.40 | lip and label anchor on +Z; surface 0 `wood_warm` is the tray body, the same wood as the table top (see Fix round 1) |
| `paper_stack` | 0.23 × 0.05 × 0.19 | 0.35 × 0.08 × 0.29 | one form bundle; three stacked are 0.24 high |
| `cardboard_box_open` | 0.70 × 0.34 × 0.63 | 1.06 × 0.51 × 0.94 | contents anchor y 0.016; label anchor (0.1, 0.12, 0.186) on +Z. As built, the scene's collision is 0.71 wide and its default `Text` sits at z 0.192 |
| `parcel_token` | 0.21 × 0.16 × 0.17 | 0.21 × 0.16 × 0.17 (scale 1) | C4 item |
| `office_trolley` | 0.56 × 0.94 × 1.00 | 0.84 × 1.41 × 1.50 | handle on -Z; has a separate `office_trolley_load` mesh (0.46 × 0.51 × 0.79, y 0.19 to 0.70) |
| `storage_shelf` | 1.06 × 1.52 × 0.41 | 1.59 × 2.28 × 0.61 | shelf anchors y 0.117, 0.447, 0.777, 1.107 (× 1.5 = 0.18, 0.67, 1.17, 1.66). As built, collision centred at y 0.75 |
| `file_folder` | 0.35 × 0.27 × 0.05 | 0.53 × 0.40 × 0.07 | upright folder, face +Z |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.56 × 2.12 × 0.56 | |
| `rug` | 2.72 × 0.03 × 1.82 | 4.07 × 0.04 × 2.72 | flat, no collision |
| `floor_arrow` | 0.50 × 0.004 × 0.36 | the same (scale 1) | tip toward -Z at 0°; -90° points +X, 90° points -X |
| `floor_planter` | 0.69 × 1.35 × 0.69 (measured) | scale 1 | 0.50 pot, foliage spread 0.69 |
| `office_pier` | 0.57 × 4.30 × 0.57 (measured) | scale 1 | |
| `photocopier` | 1.20 × 1.25 × 0.60 (measured) | scale 1 | `paper_warm` body, `screen_dark` glass, brass; front +Z |

## Top-down plan

One character is 0.25 m. Character i is centred on x = -7.0 + 0.25 i, so the centre line x 0 falls on a character, and each row's z is printed on the right. The back wall is at the top and the camera side at the bottom. `:` outlines the four zones (outlines snap to the 0.25 m grid; the real gaps are in "Routes and sight lines"). The plan was rasterised by a script from the footprints in the Layout table, with the trolley's 98° turn applied, so it is to scale. The forms (`f`) and items (`i`) are drawn as 0.26 m and 0.25 m markers so each one shows on the grid; their true sizes are in the Layout table.

```
#########################################################  z -5.12
# ::::KKKKK:::                             ::SSSSSSSppp #  z -4.88
# :LL KKKKK  :                             : SSSSSSSppp #  z -4.62
# :LL        :                             : SSSSSSSppp #  z -4.38
# :LL        :                             :          : #  z -4.12
# WWWWW      :                             :      WWWWW #  z -3.88
whWfWWf      :                             :      WiWiWhw  z -3.62
whWfWWf      :                             :      WiWiWhw  z -3.38
whWWWWW      :                             :      WiWiWhw  z -3.12
whWfWWf      :                             :      WWWWWhw  z -2.88
whWfWWf      : ::::WWWWWWWWWWWWWWWWWWW:::: :      WiWiW #  z -2.62
whWfWWf      : PP  WWWWWWWWnnnWWWWWWWW  PP :      WiWiW #  z -2.38
whWfWWf   <  : PP  WWWWWWWWWWWWWWWWWWW  PP :      WWWWW #  z -2.12
whWWWWW   <  : PP  WttWWttWtttWttWWttW  PP :      WiWiW #  z -1.88
whWfWWf::::::: :   WttWWttWtttWttWWttW   : :::::::WWWWW #  z -1.62
#              :    ~~~~~~~~~~~~~~~~~    :             hw  z -1.38
# :::::::::::  :    ~~~~~~~~~~~~~~~~~    :             hw  z -1.12
# : XXXXXX ^^  :    ~~~~~~~~~~~~~~~~~    :             hw  z -0.88
# : XXXXXX  :  :    ~~~~~~~~~~~~~~~~~    :             hw  z -0.62
# : XXXXXX  :  :    ~~AAAABBBBBCCCC~~    :             hw  z -0.38
# : XXX    ^^  :    ~~AAAABBBBBCCCC~~    :             hw  z -0.12
E :        ^^  :    ~~AAAABBBBBCCCC~~    :             hw  z  0.12
E :         :  :    ~~~~~~~~~~~~~~~~~    :             hw  z  0.38
E :         :  :    ~~~~~~~~~~~~~~~~~    :             hw  z  0.62
E :    >   ^^  :::::~~~~~~~~~~~~~~~~~:::::             hw  z  0.88
E :    >    :                                          hw  z  1.12
E :         :                                           #  z  1.38
E :         :                                       ppp #  z  1.62
# :         :                                       ppp #  z  1.88
# :         :                                           #  z  2.12
# :         :                                          hw  z  2.38
wh:         :                                          hw  z  2.62
wh:         :                                          hw  z  2.88
wh:         :                                          hw  z  3.12
wh:         :                                          hw  z  3.38
# ppp       :                                       ppp #  z  3.62
# ppp       :                                       ppp #  z  3.88
# ppp::::::::                                       ppp #  z  4.12
#                                                       #  z  4.38
```

| Mark | Meaning |
| --- | --- |
| `#` `w` `h` `E` | wall, window, heater cover, lift opening (left wall, z 0.10 to 1.70) |
| `W` `n` `t` | work tables (FUR-03); the TOTAL counter (UI-02) on the centre line; five trays (PRP-02) along the packing table's front edge |
| `A` `B` `C` | the three labelled open boxes (OBS-01), on the floor in front of the packing table |
| `~` | ochre rug under the boxes (accent 2) |
| `P` | the two piers framing the packing table |
| `f` | the twelve form bundles (PRP-02) in two rows of six on the forms table (the 0.25 m grid shows them unevenly; they are evenly spaced 0.4 m apart) |
| `i` | the ten items (PRP-01 parcel tokens) in two rows of five on the items table |
| `X` | the obstacle: the stuck trolley (OBS-02), turned 98° |
| `>` `^` `<` | the five ochre floor arrows of the open walkway (accent 1) |
| `L` `K` `S` `p` | floor lamp with the ochre shade (accent 3); photocopier; storage shelf with folders; floor planters (front corners, back right, and the right-wall planter on the `Right04` pilaster line) |
| `1`-`4` | zone outlines: 1 arrival, 2 forms supply, 3 packing station, 4 items supply |

## Zones

| Zone | Job | Anchor | Contents | Extent (x, z) |
| --- | --- | --- | --- | --- |
| 1 Arrival | where the player steps out of the lift and meets the obstacle | the lift door and the trolley | lift landing (kept clear), the stuck trolley, five floor arrows, front-left planter | x -6.60 to -3.90, z -1.25 to 4.20 |
| 2 Forms supply | where printed forms wait: the source for C1-C3 | the forms table along the left wall | forms table with 12 form bundles, ochre floor lamp at its back end, photocopier under the banner and clock | x -6.60 to -3.70, z -4.95 to -1.45 |
| 3 Packing station | the focal point: every box and tray and the TOTAL display, on the centre line under the floor board | the packing table (two work tables end to end) | packing table, TOTAL counter, five trays, three labelled boxes, ochre rug, two piers at the table's ends | x -3.45 to 3.45, z -2.80 to 1.10 |
| 4 Items supply | where the C4 items wait, and the mirror of zone 2 | the items table along the right wall | items table with 10 parcel tokens, storage shelf with three folders under the emblem, back-right planter | x 3.70 to 6.60, z -4.95 to -1.45 |

The front-right planter and the right-wall planter (`PlanterMidRight`, on the `Right04` pilaster line) frame the open right-hand floor and balance the left side's trolley, lamp and copier. They belong to no zone.

## Layout

Every group is a `Node3D` under `Props`, at **scale 1**, and group positions are world positions. Children carry their own scale (1.5 for the prop models, 1 for planters, piers, arrows and the C4 items). "Local" is the child's position inside its group, and because the groups are at scale 1, local offsets are world offsets. Turns are about Y, and +Z faces the camera. A positive turn is counter-clockwise seen from above; 90° turns a piece's +Z toward +X.

| Group (origin) | Piece | Scene or model | Asset ID | Purpose | Local | World footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `PackingStation` (0, 0, -2.10) | `TableLeft`, `TableRight` | `work_table.tscn` (built for floor 4), scale 1.5 | FUR-03 | the packing table, two tables end to end on the centre line | (-1.215, 0, 0), (1.215, 0, 0) | x -2.43 to 2.43 (seam at x 0, 0.003 apart), z -2.71 to -1.49 | 0° | long side along X | yes |
| | `TotalCounter` | `numeric_counter.tscn`, `Text` "0", scale 1.5 | UI-02 | the TOTAL display for C1-C4, on the room's centre line at the back of the table | (0, 0.93, -0.30) | (0, 0.93, -2.40); z -2.56 to -2.24 | 0° | +Z | no |
| | `Tray1`-`Tray5` | `paper_tray.tscn`, scale 1.5, no label, body overridden to cream paper (Fix round 1) | PRP-02 | C3 stacks (trays 1-4) and C4 trays (all five) | (-1.8, 0.93, 0.30), (-0.9, ...), (0, ...), (0.9, ...), (1.8, 0.93, 0.30) | z -2.00 to -1.60; 0.40 apart; the middle tray stays on the centre line over the 0.003 m seam (see Fix round 1) | 0° | lip +Z | no |
| | `BoxA`, `BoxB`, `BoxC` | `cardboard_box_open.tscn`, `Text` "A", "B", "C", scale 1.5 | OBS-01 | the labelled boxes for C1 and C2 | (-1.2, 0, 2.0), (0, 0, 2.0), (1.2, 0, 2.0) | z -0.57 to 0.37; x -1.73 to -0.67, -0.53 to 0.53, 0.67 to 1.73 (0.13 apart; the scene's collision is 0.71 wide); 0.92 in front of the table, so the player stands between the table and the boxes. As built, each letter sits on the front flap: `Text` at local (0, 0.296, 0.246), tilted back about 62°, `pixel_size` 0.0026 | 0° | label +Z | yes |
| | `Rug` | `rug.tscn`, scale 1.5, field `cloth_ochre_rug`, border `kraft_body` (Fix round 1) | decor | anchors the packing line; accent 2. Tucks 0.33 under the table's front edge, runs 0.30 past the boxes' sides and 0.54 in front of them; the standing strip between table and boxes is on the rug | (0, 0, 1.65) | x -2.04 to 2.04, z -1.81 to 0.91 | 0° | - | no |
| `Piers` (0, 0, -2.10) | `PierLeft`, `PierRight` | `office_pier.tscn` (built for floor 4), scale 1 | decor | the requested pillars: they frame the packing table symmetrically, roughly on the line of the back wall's centre pilasters (x ±2.85 to ±3.35) | (-3.15, 0, 0), (3.15, 0, 0) | x ±2.87 to ±3.43, z -2.38 to -1.82; 4.29 tall; 0.44 from the table ends | 0° | - | yes |
| `FormsTable` (-5.90, 0, -2.70) | `WorkTable` | `work_table.tscn`, scale 1.5 | FUR-03 | the forms table, against the left wall under the rear window | (0, 0, 0) | x -6.51 to -5.29 (0.09 off the heater cover), z -3.91 to -1.49 | 90° | long side along Z; the player works from +X | yes |
| | `Form1`-`Form6` | `paper_stack.tscn`, scale 1.5 | PRP-02 | form bundles, west row | (-0.30, 0.93, -1.0), (-0.30, 0.93, -0.6), (-0.30, 0.93, -0.2), (-0.30, 0.93, 0.2), (-0.30, 0.93, 0.6), (-0.30, 0.93, 1.0) | x -6.20; z -3.70 to -1.70 | 0° | up | no |
| | `Form7`-`Form12` | the same | PRP-02 | form bundles, east row (nearer the player) | (0.30, 0.93, -1.0) ... (0.30, 0.93, 1.0) | x -5.60; z -3.70 to -1.70 | 0° | up | no |
| | `FormsLamp` | `floor_lamp.tscn`, scale 1.5, shade overridden to ochre | decor | marks the forms supply corner; accent 3 | (-0.30, 0, -1.70) | (-6.20, 0, -4.40); x -6.48 to -5.92, z -4.68 to -4.12; 0.32 from the copier's end | 0° | - | yes |
| | `Photocopier` | `photocopier.tscn`, scale 1 | decor | the copy room's signature piece, centred under the banner and clock (x -5.00); replaces the left shelf and its folders | (0.90, 0, -2.00) | (-5.00, 0, -4.70); x -5.60 to -4.40, z -5.00 to -4.40 (0.05 off the back wall); 1.25 tall, below the banner (y 2.30) | 0° | +Z (front drawer) | yes |
| `ItemsTable` (5.90, 0, -2.70) | `WorkTable` | `work_table.tscn`, scale 1.5 | FUR-03 | the items table, against the right wall; mirrors the forms table | (0, 0, 0) | x 5.29 to 6.51 (0.09 off the heater cover), z -3.91 to -1.49 | 90° | the player works from -X | yes |
| | `Item1`-`Item5` | `parcel_token.tscn` (built for floor 4), scale 1 | PRP-01 | C4 items, west row (nearer the player) | (-0.25, 0.93, -0.8), (-0.25, 0.93, -0.4), (-0.25, 0.93, 0), (-0.25, 0.93, 0.4), (-0.25, 0.93, 0.8) | x 5.65; z -3.50 to -1.90 | 0° | label +Z | no |
| | `Item6`-`Item10` | the same | PRP-01 | C4 items, east row | (0.25, 0.93, -0.8) ... (0.25, 0.93, 0.8) | x 6.15; z -3.50 to -1.90 | 0° | label +Z | no |
| | `StorageShelf` | `storage_shelf.tscn`, scale 1.5 | decor | centred at x 5.00, mirroring the copier across the centre line, under the emblem (x 4.92) | (-0.90, 0, -1.945) | (5.00, 0, -4.645); x 4.21 to 5.79, z -4.95 to -4.34 | 0° | +Z | yes |
| | `Folder1`, `Folder2` | `file_folder.tscn`, scale 1.5, cover overridden to cream (Fix round 1) | decor | upright folders on the second shelf, facing the camera | (-0.45, 0.67, -1.945), (-1.05, 0.67, -1.945) | x 5.45, 4.85 | 0° | +Z | no |
| | `Folder3` | the same | decor | upright folder on the third shelf | (-0.65, 1.17, -1.945) | x 5.25 | 0° | +Z | no |
| | `PlanterBackRight` | `floor_planter.tscn`, scale 1 | decor | ends the items-supply corner beside the shelf; balances the lamp on the left | (0.30, 0, -1.85) | (6.20, 0, -4.55); foliage x 5.85 to 6.55, z -4.90 to -4.20; foliage 0.06 from the shelf's end (pot 0.16), 0.29 behind the table | 0° | - | yes |
| `Planters` (0, 0, 0) | `PlanterFrontLeft` | `floor_planter.tscn` (built for floor 4), scale 1 | decor | frames the arrival corner | (-6.20, 0, 3.85) | foliage x -6.55 to -5.85, z 3.50 to 4.20 (on the solid wall section, clear of the heater cover) | 0° | - | yes |
| | `PlanterFrontRight` | the same | decor | frames the open front floor; balances the left | (6.20, 0, 3.85) | foliage x 5.85 to 6.55, z 3.50 to 4.20 | 0° | - | yes |
| | `PlanterMidRight` | the same | decor | Fix round 1 (R6): fills the empty right-hand middle band on the `Right04` pilaster line (z 1.48 to 1.98), on the solid wall section between two windows; same x as the other right-side planters | (6.20, 0, 1.75) | foliage x 5.85 to 6.55, z 1.40 to 2.10; 0.05 inside the heater covers' face (x 6.60), 0.17 off the pilaster foot, 0.26 and 0.21 clear of the heater covers to the north and south | 0° | - | yes |
| `Obstacle` (-5.40, 0, -0.55) | `Trolley` | `office_trolley.tscn`, scale 1.5, `office_trolley_load` hidden | OBS-02 | the stuck trolley beside the open walkway | (0, 0, 0) | x -6.23 to -4.63, z -1.07 to -0.03 | 98° (90° plus 8° askew, the R3 exception) | handle toward -X (the wall) | yes |
| `FloorMarkings` (0, 0, 0) | `Arrow1` | `floor_arrow.tscn`, scale 1, fill overridden to ochre | decor (part of the obstacle) | out of the lift | (-5.20, 0.0085, 0.90) | x -5.38 to -5.02 | -90° (tip +X) | up | no |
| | `Arrow2`-`Arrow4` | the same | decor | north past the trolley's east end, 0.15 m clear of it | (-4.20, 0.0085, 0.90), (-4.20, 0.0085, 0.00), (-4.20, 0.0085, -0.90) | x -4.45 to -3.95 | 0° (tip -Z) | up | no |
| | `Arrow5` | the same | decor | the turn into the forms table | (-4.50, 0.0085, -2.10) | x -4.68 to -4.32 | 90° (tip -X) | up | no |

`FloorObjectConfig.interactive_objects` (currently empty), in the format floors 1, 2 and 4 use:
- `Props/PackingStation/TotalCounter`, `BoxA`, `BoxB`, `BoxC` and `Tray1`-`Tray5`
- `Props/FormsTable/Form1`-`Form12`
- `Props/ItemsTable/Item1`-`Item10`

Decor, the obstacle, the piers, the planters and the arrows are not interactive.

## Routes and sight lines

| Check | Result |
| --- | --- |
| Lift opening | fully clear. The landing (x -6.85 to -5.25, z 0.10 to 1.70) is empty apart from the flat `Arrow1`; the trolley's south edge is 0.13 m north of the opening. Nothing stands in front of the call plate (z 1.95 to 2.15) |
| Narrowed lane (the obstacle) | the direct lane from the lift north to the forms table, along the left wall. Beside the trolley, 0.49 m remains to the `Left07` pilaster (x -6.72) and 0.62 m to the wainscot (x -6.85). This fails R5 on purpose. The trolley is 0.42 m short of the forms table's south end, so it reads as left in the lane, not as part of the table |
| Open walkway | from the landing east, then north along the arrows past the trolley's east end: 2.90 m between the trolley (x -4.63) and box A (x -1.73), then 1.86 m between the forms table (x -5.29) and the left pier (x -3.43) |
| Lift to packing station | the open band z 0.37 to 1.70 from the landing east, past the front of the boxes, at least 1.3 m deep; the player then steps into the standing strip between the packing table and the boxes (0.92 m deep, z -1.49 to -0.57) from either end, where 1.1 m or more of open floor lies between the box ends (x ±1.73) and the piers' line (x ±2.87). From the strip every tray is 0.1-0.5 m away and the TOTAL display 0.9 m |
| Packing station to items table | 1.86 m between the right pier (x 3.43) and the items table (x 5.29). The right-hand floor from the rug (x 2.04) to the right-wall planters (x 5.85) stays open, 3.8 m wide |
| Behind the packing table | 1.63 m from the table's back (z -2.71) to the shelf's front (z -4.34), 1.69 m to the copier's front (z -4.40); kept empty |
| Gaps between groups | packing table to piers 0.44; forms table group (table, lamp, copier) to the trolley 0.42; boxes to the piers' line 1.14; piers to the supply tables 1.86; right pier to the right shelf 0.78 (diagonal); right-wall planter to the items table 2.89 (in z) and to the rug 3.81; everything else over 1 m |
| Gaps within groups | trays 0.40 apart, 0.11 inside the table's front edge; TOTAL counter 0.24 behind the middle tray; boxes 0.13 apart and 0.92 in front of the table (the standing strip); forms 0.11 apart in z and 0.25 in x; items 0.24 apart in z and 0.29 in x; forms table to lamp 0.20; lamp to copier 0.32; items table to the right shelf 0.43 and to the back-right planter 0.29; right shelf to that planter's foliage 0.06 (pot 0.16), a planned plant at the end of the shelf as on floor 4 |
| Wall offsets | supply tables 0.09 off the heater covers; copier 0.05 and shelf 0.10 off the back wall; lamp 0.28 off the left heater cover; planters' foliage 0.05-0.11 inside the heater covers' face, pots 0.40 off the side walls |
| Overlaps | none. The footprints were checked by script against each other, the walls, the heater covers, the pilasters and the lift opening. The only shared edge is the 0.003 m seam between the two packing tables. The rug runs under the front 0.18 m of the packing table on purpose |
| TOTAL counter | on the centre line under the floor board, in front of the board's lower edge; nothing tall between it and the camera |
| Boxes and trays | box labels face +Z and are on the camera side. The boxes are 0.51 tall, below the table top (0.93), so the trays stay visible over them. The open box interiors face up toward the camera |
| Pier strips | the hidden strips (|x| 3.4 to 4.2) fall on the empty floor behind the table's ends; the copier (x -4.40) and the right shelf (x 4.21) are both clear of them |
| Lamp | its top (2.12 at z -4.12) projects onto the back wall at about y 1.0. It stands 0.57 m below the back-left sconce, so it does not cover it |
| Sun | the afternoon shafts cross the right half of the rug, the items table and the front-right floor. That is why the rug takes its own darker ochre (`cloth_ochre_rug`) and a kraft border: lit, it should match the arrows and lamp shade in shade (see Finishes). The right-wall planter stands in the sun on purpose, to give the bright right half some mass |
| Clear floor | the footprints, rug included, cover about 33 m² of about 124 m² of usable floor. About 73% stays clear, mostly the open front third |

## Finishes

Each finish is a material override on the instance's `Model` meshes (turn on Editable Children for the instance and its `Model`, as floors 2 and 4 do). The shared scenes and models stay unchanged.

| Piece | Material | Becomes | Why |
| --- | --- | --- | --- |
| `Arrow1`-`Arrow5` | `paint_lobby_blue` (surface 0 of `Model/floor_arrow_body`, the fill) | `paint_ochre` #d5b75f, roughness 1.0 | accent 1; the theme trim as it is |
| `Rug` | surface 0 `cloth_sage` (the field); surface 1 `paper_warm` (the border) | field: `cloth_ochre_rug`, starting at Color(0.62, 0.50, 0.24) (#9e803d), roughness 1.0. Border: `kraft_body` #b98a52 | accent 2. Fix round 1: in the afternoon sun the shared ochre rendered as saturated lemon and the cream border as the brightest surface in the room. The darker field is tuned by re-rendering until the lit rug matches the gold of the arrows and lamp shade; the kraft border keeps the edge visible without glare and belongs to the theme's cardboard tones |
| `FormsLamp` | `cloth_sage` (the shade) | `cloth_ochre` #d5b75f | accent 3, the theme trim as it is |
| `Trolley` | `Model/office_trolley_load` | `visible = false` | the load is cardboard boxes, which would read as a fourth box on a floor where boxes are counted. The trolley's collision is unchanged |
| `BoxA`-`BoxC` | - | unchanged | kraft boxes with cream label panels are the theme. As built, `Text` is an ink-coloured `Label3D` letter in Fredoka on each box's front flap: local (0, 0.296, 0.246), tilted back about 62° so it faces the camera, `pixel_size` 0.0026. (The scene's default `Text` sits at the label anchor, z 0.192) |
| `Tray1`-`Tray5` | surface 0 `wood_warm` (the tray body) | `paper_warm` #f4ecd8 (cream paper) | Fix round 1 (R10): the wood tray body matched the wood table top and read only as faint outlines. Cream trays stand out against the orange top, and the ink outline and brass trim keep the form bundles in them legible. Use the shared `paper_warm` material, not a new one |
| `Folder1`-`Folder3` (right shelf) | surface 0 `kraft_dark` (the cover) | `paper_warm` #f4ecd8 | optional fix: kraft folders vanished against the wood and kraft shelf. Cream covers read as paper files from the camera. They are already upright (0.40 tall, face +Z) |
| work tables, form bundles, items, shelf, photocopier, planters, piers | - | unchanged | warm wood, kraft, cream paper and brass are already the theme |

`paint_ochre` (arrows), `cloth_ochre` (lamp shade) and `cloth_ochre_rug` (rug field) are floor-owned `StandardMaterial3D` resources. The arrows and shade stay at the theme trim #d5b75f, which reads as a darker gold where they stand out of the sun. The rug lies in the sun, so it gets its own darker value; tune `cloth_ochre_rug` by re-rendering until the lit rug, the arrows and the shade read as one gold. The arrows must stay lighter than the tiles; never darken them toward the tiles. If floors 6-8 need an ochre too, move all three into the shared office materials.

## Style check

| Rule | How the design meets it | Expected score |
| --- | --- | --- |
| R1 Zones | four zones (arrival, forms supply, packing station, items supply), each with one job and one anchor, separated by 1.6 m or more of clear floor | 5 |
| R2 Focal point | the packing table and its TOTAL display are on the centre line under the floor board. The trays are mirrored 2 + 1 + 2 and the boxes 1 + 1 + 1, the piers frame the table's ends, and the two supply tables mirror each other on the side walls. Nothing tall stands between the table and the camera | 5 |
| R3 Alignment | everything is square (0°, 90° or -90°) and on the 0.05 m grid, except the two packing tables at x ±1.215 (they must meet at the seam). Trays, boxes, forms and items are in evenly spaced rows. The copier (x -5.00) and the right shelf (x 5.00) now mirror each other across the centre line, and the three right-side planters share x 6.20. The trolley is deliberately 8° askew | 5 |
| R4 Groupings | the packing table has its display, trays, boxes and rug; each supply table has its props in tidy rows plus a lamp or a planter at its back end; the copier and the shelf (with its folders) sit behind them; the obstacle has its arrows. The rug, moved 0.15 m back, now runs 0.54 m in front of the boxes, close to the guide's 0.3-0.5 m, and still holds the standing strip | 4-5 |
| R5 Clearance | every walkway is 1.86 m or more; groups are 0.42 m or more apart; wall pieces are 0.09-0.10 m off. The narrowed lane fails on purpose (the obstacle) | 4 |
| R6 Balance | tall pieces spread across the view: lamp and copier on the left, shelf and back planter on the right, the piers in the middle, planters in both front corners, and (Fix round 1) a planter on the right wall's middle band. That planter fills the 5 m of empty right-hand floor between the items table and the front planter, against the trolley's mass on the left | 4 |
| R7 Restraint | 2-4 decor pieces per zone: arrival has 1 planter and the arrows; forms supply has 1 lamp and 1 copier; packing has 1 rug and 2 piers; items supply has 1 shelf, 3 folders and 1 planter. The two right-wall planters outside the zones frame the open floor. Paper and box decor is left out on purpose. About 73% of the floor stays clear | 5 |
| R8 Palette | cream, kraft, warm wood and brass throughout, plus one ochre accent from the theme, repeated three times (arrows, rug, lamp shade). The new planter is green and brass, so the count stays at three. Fix round 1: the rug takes a darker sun-compensated ochre and a kraft border, so in the render all three read as one gold and nothing is brighter than the cream walls | 4 (5 once the re-render confirms the match) |
| R9 Story | the room reads as a packing line: forms in, packed in equal groups, counted on the TOTAL display, with a stuck trolley left by the lift | 5 |
| R10 Camera | every prop and label is in view. The trays are now cream on the orange table top, the box letters sit on the front flaps facing the camera, and the folders are cream on the shelf. The pier strips hide only empty floor, and the trolley hides nothing that matters | 4 |

## Missing

### Models

Nothing is missing. The photocopier below has been built and placed; the brief is kept as the record.

| Model | Kind | Brief |
| --- | --- | --- |
| `photocopier.glb` (built) | decor, `environment-artist` | **Purpose:** the one piece that says "copy room" without being paper or a box. It replaces the left storage shelf, in the same footprint under the banner (see Decisions). **Size:** built at scale 1; a cabinet-style copier 1.20 wide × 1.25 tall × 0.60 deep, origin at the bottom centre. **Materials:** `paper_warm` cream body panels, `wood_ink_trim` base plinth, a `screen_dark` lid glass and a small `screen_dark` control panel on the top right with brass buttons (never lit, and never shaped like the `numeric_counter`, so it does not read as UI-02); one `brass` handle on the front drawer; `ink_outline`. No paper in the output tray: an empty kraft tray lip only. **Silhouette:** a chunky rounded box with a raised lid on top and a front paper drawer; low-poly, office-retro, like the other furniture. Scene `photocopier.tscn` with one `BoxShape3D` 1.20 × 1.25 × 0.60 at y 0.625; not interactive |

There are no missing interactive models. The interactables-artist has nothing to build: `numeric_counter`, `paper_tray`, `paper_stack`, `cardboard_box_open` and `parcel_token` all exist.

### Object scenes (set-dresser)

Build each new scene like the existing ones (`Model`, plus `Body/Collision` with one `BoxShape3D` around the mesh bounds, plus an optional `Text`). Add it to `features/world/scenes/objects/objects.txt` and to the asset guide's "Object scenes" table.

| Scene | Collision (native units) | `Text` |
| --- | --- | --- |
| `cardboard_box_open.tscn` (built) | as built 0.71 × 0.34 × 0.63 at y 0.16 | empty `Label3D` at (0.1, 0.12, 0.192), facing +Z; on this floor each instance moves it onto the front flap (see Finishes) |
| `storage_shelf.tscn` (built) | as built 1.06 × 1.52 × 0.41 at y 0.75 | none |
| `work_table.tscn`, `parcel_token.tscn`, `file_folder.tscn`, `floor_planter.tscn`, `office_pier.tscn` | built for floor 4; reuse unchanged | as on floor 4 |

### Materials

`paint_ochre`, `cloth_ochre` and (Fix round 1) `cloth_ochre_rug`, floor-owned. The tray and folder overrides reuse the shared `paper_warm`, and the rug border reuses the shared `kraft_body` (see Finishes).

## Decisions and open questions

| Topic | Decision or question | Recommendation |
| --- | --- | --- |
| Paper and box decor | The style guide's decor kit offers paper and boxes, but on this floor both are counted puzzle props. Any decor stack, tray or box would break the count | None placed. The paper and cardboard tones come from the props themselves, the shelves (wood and kraft) and the cream folders. The trolley's built-in box load is hidden |
| Which box model | C1 and C2 put forms *into* boxes, and the closed `cardboard_box` has no contents anchor | Use `cardboard_box_open` (OBS-01 shape, contents anchor), which needs a new scene with a `Text` (see Missing) |
| What the C3 "stacks" and C4 "items" are | The guide names stacks and items but no model for them | Stacks: three bundles stacked in one tray (trays 1-4), so no extra prop. Items: PRP-01 parcel tokens, kraft parcels that suit the cardboard theme and differ in shape from the form bundles |
| Items fit in a tray | Two items per tray. Two parcel tokens at scale 1.5 (0.63 m side by side) do not fit a tray's inside (about 0.45 × 0.35 m) | Place the items at scale 1 (0.21 m each), so two sit side by side in a tray. If the puzzle code prefers scale 1.5, it must stack the two items instead |
| Tray labels | Only the boxes are "labelled" in the guide. Numbering the trays 1-5 risks being read as values | Trays stay unlabelled; the boxes carry A, B and C |
| The trolley "narrows" rather than blocks | The guide says the trolley narrows the route and stands beside the walkway; floor 4's pallet fully blocked its aisle | The lane beside the trolley stays at about 0.5 m, too narrow for a comfortable route but not sealed. The arrows show the open walkway. If the player body (not yet in the repository) turns out narrower than 0.5 m, push the trolley 0.1 m west |
| Accent colour is yellow | Ochre is this floor's `theme_trim`, and the art direction reserves yellow for attention and code flow | Keep it. All three uses mark attention (the route, the work spot, the supply start). The TOTAL digits are already yellow, which agrees |
| Photocopier | Built and placed at (-5.00, 0, -4.70) in place of the left storage shelf and its folders | Done. The right shelf moves to x 5.00 so the copier and shelf mirror each other across the centre line |
| Department banner | The shell's banner reads "LOBBY & ADMIN" on floor 5 | Out of this spec's scope (scene text). If the chapter has a department name for floors 5-8, set it in the scene's `DeptBanner/Text` |
| Floor 4 dependency | The planter, pier and five object scenes are being built for floor 4 | Build floor 5 after those exist. Re-measure `floor_planter` and `office_pier` with `measure_objects.gd` once they are imported, and adjust the planter and pier positions if their size differs from the briefs |
| Tray on the seam | The middle tray sits over the 0.003 m seam between the two packing tables at x 0 | Keep it. Shifting trays 2-4 off x 0 would break either the 0.40 m spacing or the 2 + 1 + 2 symmetry on the centre line, and the seam is hidden under a 0.50 m tray. Cream trays (Fix round 1) also hide the seam better than wood ones |

## Fix round 1

The floor was built, and the room-critic scored it 3.7, with three required fixes (R6, R8 and R10 at 3). Changes to this spec:

| Rule | Problem in the build | Change | Rows changed |
| --- | --- | --- | --- |
| R8 | In the afternoon sun the ochre rug rendered as saturated lemon and its cream border as the brightest surface in the room, while the arrows and shade, in shade, read darker gold | Rug field gets its own `cloth_ochre_rug`, starting at Color(0.62, 0.50, 0.24), tuned by re-rendering until the lit rug matches the arrows and shade. Rug border (surface 1) is overridden to `kraft_body` #b98a52 | Finishes `Rug`; Materials |
| R6 | Heavy back-left, empty front-right: about 5 m of empty floor between the items table and the front planter | New `Planters/PlanterMidRight`, `floor_planter.tscn` at (6.20, 0, 1.75), on the `Right04` pilaster line, on the solid wall section between two windows. A planter rather than a lamp, so the accent stays at three uses | Layout `Planters`; plan; Routes |
| R10 | The five trays read only as faint outlines on the orange table top | Tray body (surface 0, `wood_warm`) overridden to `paper_warm` cream. Trays stay at x -1.8, -0.9, 0, 0.9, 1.8 (see "Tray on the seam") | Layout `Tray1`-`Tray5`; Finishes |
| R4 (optional) | Rug ran 0.69 m in front of the boxes | Rug moved 0.15 m back to (0, 0, 1.65) local, world z -1.81 to 0.91: 0.54 m in front of the boxes and 0.33 m under the table's front edge | Layout `Rug` |
| R3 (optional) | The right shelf (x 4.90) did not mirror the copier (x -5.00) | `ItemsTable/StorageShelf` at local (-0.90, 0, -1.945), world (5.00, 0, -4.645); folders shifted 0.10 m with it, to x 5.45, 4.85 and 5.25 | Layout `StorageShelf`, `Folder1`-`3` |
| R10 (optional) | Kraft folders vanished against the shelf | Folder covers (surface 0 `kraft_dark`) overridden to `paper_warm`; they are already upright, facing +Z | Finishes `Folder1`-`3` |

Also brought in line with the build: the left `StorageShelf` and its three folders are replaced by the `Photocopier` (`FormsTable` child, local (0.90, 0, -2.00), world (-5.00, 0, -4.70)); the box letters sit on the front flaps; `cardboard_box_open` collision is 0.71 wide with its default `Text` at z 0.192; `storage_shelf` collision is centred at y 0.75.

Clearance re-check (`f5_check.awk`, footprints from the Layout table): no overlaps. Every gap under 0.4 m is inside a group (trays, boxes, forms, items; lamp to copier 0.32; right shelf to the back-right planter 0.06 at the foliage) or is a deliberate wall offset. The new planter is 2.89 m from the items table and 3.81 m from the rug. The lift landing, the 2.90 m open walkway and the standing strip are unchanged; the rug's move to z 0.91 keeps it clear of the arrows (x -4.45 and west).
