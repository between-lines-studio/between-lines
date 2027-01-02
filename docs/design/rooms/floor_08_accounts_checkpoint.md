# Floor 8: Accounts Checkpoint, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_08_accounts_checkpoint.tscn` (built: shell, theme, lighting, camera and the `Props` node with all the groups in Layout) |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`, `HeaterCovers` **visible** on this floor), `lighting_golden.tscn` (`LightingGolden`: low golden sun through the right-wall windows, warm lamps), `PreviewCamera` (keep as is). No `Flicker` on this floor |
| Theme | `features/world/resources/office/themes/floor_08_accounts_checkpoint.tres` (walls warm cream #e2ddd3, warm tiles #8c7d6d / #796b5d, grout #4d453c, trim red #b65c4f) |
| Concept | "An accounts checkpoint": a long checkpoint counter runs across the room and divides the public side, where the lift opens, from the accounts office behind it. A client's work order stands on the counter's ledge. Behind the counter, the clerk's station holds the copy dial, four copy trays and twelve page stacks, and the invoice board behind it shows how many pages the job is billed for. The counter has two gaps. The near one, beside the lift, is blocked by a delivery cart just out of the lift, so the way in is the side entrance at the counter's far end |
| Status | Approved and built |
| Test | `features/world/tests/unit/objects/test_floor_08_props.gd` (exists; it pins the positions, facings, scales and texts in Layout) |

## Story

An orderly accounts office where a client's work order is handed over the checkpoint counter, the clerk sets the copy dial and lays page stacks into copy trays, and the invoice board behind shows the pages billed, so a wrong copy count shows up as an invoice for too many pages.

**Accent:** discrepancy red, from the theme's trim #b65c4f. It is used three times, all as matte cloth and all at least 4 m from the copy dial: the two waiting chairs' seats and the arrival lamp's shade, each overridden to a floor-owned `cloth_red` Color(0.71, 0.36, 0.31). In the mock-up camera render they sample at hue 11-13°, saturation 0.72-0.75, against hue 19-20° for the desks and the native terracotta seats. The shift is small but visible: they read brick red beside the orange wood, not as another orange. Red means error (R8), so the copy dial and the station carry no red at all. The only lit red in the room is the puzzle's own highlight on the dial's digits (see Finishes).

## Challenge walkthrough

This section lists each step of the floor-8 challenges as the player does it, and the physical spot it uses. It covers interior layout only. Showing values, moving stacks and checking results belong to the puzzle code, which is not part of this spec.

| Challenge | What the player does | Props used | Where (world) | Start state |
| --- | --- | --- | --- | --- |
| obstacle | "A cart blocks the direct route. Use the side entrance." | `Obstacle/Cart` (OBS-02 delivery cart) is parked slightly askew in the counter's west gap, the gap right beside the lift and the short way into the accounts office. It leaves lanes of 0.19 m and 0.22 m, measured between collision boxes (cart x -5.609 to -4.614, west cabinet ends at -5.80, Desk1 starts at -4.395). The open way in is the side entrance, the counter's east gap (1.31 m), reached along the public side | cart x -5.61 to -4.62, z -1.36 to -0.05; side entrance x 4.39 to 5.70, z -1.20 to -0.09 | always in place |
| C1 `copies = 3`, `pages_per_copy = 2` | "Set three copies and two pages per copy. Run and check" | `Station/CopyDial` (UI-02, caption COPIES) is set to 3. Two of `Station/Page1`-`12` (PRP-02) go into each of `Station/Tray1`-`3` (PRP-02). `InvoiceDisplay/InvoiceBoard` (UI-01) shows pages = 6 | dial (0, 1.324, -3.025); trays x -1.00, -0.35, 0.35 (y 0.93, z -2.50); board (0, 0, -3.85) | dial "0", trays empty, board "INVOICE" |
| C2 `base = 10`, `fee = 2`, `total = base + fee * 3` | "Act out the fee calculation and addition" | The board shows the base charge of 10. The fee repeated three times is three trays with two page stacks each (the dial reads 3). The board shows total = 16 (see Decisions) | as C1 | as C1 |
| C3 `boxes = 3`, `items_per_box = 4` | "Count the items represented by the boxes" | Three copy trays are the boxes, with four page stacks piled in each (a pile of four is 0.20 m high, inside the tray). That uses all twelve stacks. The board shows 12 | trays 1-3 as C1; stacks from both ends of the station | trays empty |
| C4 `copies = 4` (debug: 4 to 3) | "Read the work order. Observe the faulty result. Find the incorrect copy count and fix it to three. Act out the corrected job and explain the mismatch" | `Checkpoint/WorkOrder` (PRP-01 job card) reads "WORK ORDER" over "COPIES" and "3" on two lines, leaning back 40° to face the camera (see Finishes). The faulty run fills all four trays with two stacks each, and the board shows 8. The dial shows 4, and the puzzle highlights it (puzzle-state variant). After the fix, the dial reads 3, tray 4 is emptied and the board shows 6 | work order (0, 1.348, -0.325), on the counter ledge on the centre line, in line with the dial and the board | work order always reads COPIES: 3 |

How the station reads from the camera:

- One line runs down the room's centre: the waiting chairs, then the work order on the counter ledge, the copy dial on the station's raised back ledge, the INVOICE board and the floor board.
- The four copy trays sit in a row on the station's work top, mirrored about the centre line. Six page stacks sit at each end, so a filled tray reads against the empty ones.
- Each tray has a flat number, 1 to 4, in front of it.

**Counts.** Each counted prop has the largest count any challenge needs:

| Prop | Count | Needed by |
| --- | --- | --- |
| Copy trays | 4 | C4's faulty run |
| Page stacks | 12 | C3 |
| Work order | 1 | |
| Copy dial | 1 | |
| Invoice board | 1 | |

No decor on this floor is a paper stack, a tray, a job card, a number token, a numeric display or a cardboard box. C3 counts "boxes", and the trays stand in for them, so the cart's built-in load of kraft boxes and teal folders is hidden (see Finishes), as on floors 5 and 7. The only paper decor is kraft file folders: one on each records shelf and one on the waiting table.

## Sources

| Source | What it requires |
| --- | --- |
| `floor-challenge-guide.md`, Floor 8 (lines 398-456) | Objective: find why an invoice requests too many pages; the work order requests three copies. Concept: debugging a faulty numeric value. Props: work order, copy dial, page stack, invoice display. Obstacle: a cart blocks the direct route; use the side entrance. C1 pages 6, C2 total 16, C3 total 12, C4 pages 8, then 6 after copies is fixed to 3 |
| `floor-asset-guide.md`, floor 8 row (line 53) | Theme: "orderly office with a red discrepancy accent". Assets: ENV-01 (shell), FUR-01 (desk and counter), PRP-01 (cards, tokens, job cards), PRP-02 (trays and paper stacks), UI-01 (board), UI-02 (numeric display). Puzzle-state variant: "Godot highlights the incorrect copy count. Do not model a separate error prop." C1 page calculation; C2 invoice calculation; C3 box calculation; C4 debug copy count. Obstacle: "OBS-02 delivery cart blocks the short route" |
| `floor-asset-guide.md`, "Object scenes" | Floors place object scenes, never GLBs. Each scene is a `Model`, plus `Body/Collision` (one `BoxShape3D`) for furniture, plus an optional `Text`. Small props on furniture, and flat decor, have no collision. A per-floor finish is a surface override on the floor's own instance |
| `interior-style-guide.md` | R1-R10. Decor kit: rug, low and side tables, floor lamp, paper, boxes, shelves and cabinets against walls. Paper stacks and trays are puzzle props here, so the only paper decor is kraft folders |
| `floor_06_invoice_corner.md`, `floor_07_stock_reconciliation.md` | The arched-shell conventions: prop scale 1.5, the display board at z -3.85 (the furthest back it can stand and still clear the floor board), back planters at x ±3.10, front planters in the solid front corners, the cart's load hidden, and `office_cart.tscn` as briefed on floor 7 |

## Room measurements

Measured with `tools/world/measure_room.gd -- 8` and `measure_objects.gd`, and checked against renders of the empty room and of a scratch mock-up of this layout (not in the repository). Units are metres. +Y is up, -Z is the back wall and +Z is toward the camera. The arched shell is the same as on floors 4 to 7. Floor 8 keeps the `HeaterCovers` visible.

| Item | Measurement |
| --- | --- |
| Floor | tiles x -7.14 to 7.14, z -5.24 to 4.44. Usable floor runs between the side wainscots at x ±6.85 (±6.60 in front of a heater cover), the back wainscot at z -5.05 (the back pilaster feet reach z -4.92) and the open front edge at z 4.45: about 13.7 × 9.5 m |
| Lift | left wall, opening z 0.10 to 1.70 (shaft x -8.44 to -6.72). The landing is kept clear: x -6.85 to -5.45, z 0.10 to 1.70. Call plate x -6.88 to -6.82, z 1.95 to 2.15, y 1.02 to 1.38 |
| Left-wall gaps | windows, not doors: rear z -3.87 to -1.53 (glass from y 1.14), front z 2.45 to 3.47 (sash glass from y 1.26). The lift is the room's only entrance |
| Left solid wall | z -5.20 to -3.90 (pilaster `Left08`), -1.50 to 0.10 (pilaster `Left07` z -1.10 to -0.60, foot face x -6.72), 1.70 to 2.42, 3.50 to 4.25 |
| Right solid wall | z -5.20 to -3.82, -2.68 to -1.57, 1.20 to 2.25, 3.45 to 4.25 (pilaster foot face x 6.72); windows between |
| Heater covers (0.10 to 0.91 high, 0.25 deep) | left rear x -6.85 to -6.60, z -3.84 to -1.56; left front z 2.48 to 3.44; right x 6.60 to 6.85 at z -3.79 to -2.71, -1.54 to 1.14 and 2.31 to 3.39 |
| Back wall | solid from y 0 to about 4.2; the back windows (x -5.84 to -4.00 and 4.00 to 5.84) start at y 4.39. Pilaster feet x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35, 6.50 to 7.00 (to z -4.92) |
| Back-wall decor | floor board x -2.21 to 2.21, y 1.44 to 4.32 ("FLOOR 8 · ACCOUNTS CHECKPOINT", "DEBUGGING"); company sign above it; department banner "LOBBY & ADMIN" x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; lobby emblem x 4.20 to 5.64, y 2.28 to 3.72; double sconces at the back pilasters |
| Camera | `PreviewCamera` at (0, 18.99, 9.90), pitched 60° down. A tall piece hides the floor behind it for (height - 0.93) / 1.73 m at work-top height |
| Missing from the room | No side door. "Use the side entrance" is met by the counter's east gap (see Decisions) |

### Sight-line rule used for every tall piece

- **Floor board.** The display board's top (y 2.79) at z -3.85 grazes the floor board's bottom edge (y 1.44), so the board must stand no further back than floor 6's z -3.85. The station desk's ledge (y 1.34) and the copy dial (y 1.88) are lower and further forward, so they stay below it.
- **Ledges.** A desk's raised ledge hides about 0.25 m of its own work top from this camera. That is why the counted props stand on the station desks, which are turned 180° so their work tops face the camera, and not behind the counter's ledge. This was checked in a mock-up crop: at 0° only the back strip of the work top showed.
- **Back wall.** The records shelves' tops (y 2.26 at z -4.96) end just under the banner (y 2.30) and the emblem (y 2.28), so both stay fully visible.

### Object sizes

Native sizes (width × height × depth) come from `measure_objects.gd`. Prop children are placed at **scale 1.5**, as on floors 1, 2 and 4 to 7, so the "in room" column is what actually stands in the room. The exceptions are:

- the planters (built to size, scale 1)
- the page stacks, at scale 1, so that twelve fit on the station and a pile fits in one tray
- the work order, at scale 2.0, so it reads from the camera, like floor 6's base tile

| Object | Native | In room |
| --- | --- | --- |
| `office_desk` | 1.46 × 0.90 × 0.74 (z -0.33 to 0.41) | 2.19 × 1.35 × 1.11. Ledge (`office_desk_counter`) local z 0.09 to 0.41 → 0.14 to 0.61, top y 1.34; work top y 0.94; `office_desk_counter_anchor` → (0, 1.324, 0.375) |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32, display faces +Z |
| `display_board` | 1.22 × 1.86 × 0.52 (z -0.30 to 0.22) | 1.83 × 2.80 × 0.78; label anchor → y 1.59 |
| `job_card` | 0.26 × 0.38 × 0.04, face +Z; `job_card_label_anchor` (0, 0.13, 0.009), `job_card_title_anchor` (0, 0.262, 0.012) | scale 2.0: 0.52 × 0.75 × 0.08 |
| `paper_tray` | 0.33 × 0.08 × 0.27, rim higher on -Z | 0.50 × 0.12 × 0.40 |
| `paper_stack` | 0.23 × 0.05 × 0.19 | scale 1: the same |
| `office_cart` | 0.51 × 0.90 × 0.79 (z -0.43 to 0.36) | 0.76 × 1.35 × 1.18 |
| `filing_cabinet` | 0.50 × 1.12 × 0.57 (z -0.27 to 0.30) | 0.75 × 1.68 × 0.85 |
| `storage_shelf` | 1.06 × 1.52 × 0.41 | 1.59 × 2.28 × 0.61; shelf anchors × 1.5: y 0.18, 0.67, 1.17, 1.66 |
| `file_folder` | 0.35 × 0.27 × 0.05, upright, face +Z | 0.53 × 0.40 × 0.07 |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.56 × 2.12 × 0.56, `cloth_sage` shade |
| `side_table` | 0.42 × 0.42 × 0.42 | 0.62 × 0.62 × 0.62; top y 0.61 |
| `visitor_chair` | 0.48 × 0.79 × 0.50 (back on -Z) | 0.72 × 1.18 × 0.75, `cloth_terracotta` seat |
| `rug` | 2.72 × 0.03 × 1.82 | 4.07 × 0.04 × 2.72 |
| `floor_planter` | 0.69 × 1.35 × 0.69 (collision 0.50 × 1.00 × 0.50) | the same |

## Top-down plan

The plan uses the following conventions:

- **Scale.** One character is 0.25 m. Character i is centred on x = -7.0 + 0.25 i, so the centre line x 0 falls on a character, and each row's z is printed on the right.
- **Orientation.** The back wall is at the top and the camera side at the bottom. `|` on the left edge is the lift opening.
- **Zones.** `:` outlines the four zones, and the digits 1-4 name them. The outlines snap to the 0.25 m grid; the real gaps are under "Routes and clearances". The back-right floor between the side entrance and the station is left outside every zone on purpose: it is the way in.
- **Accuracy.** A script rasterised the plan from the footprints in the Layout table, so it is to scale. The cart is drawn as its turned bounding box.

```
#::FFFSSSSSSS:::::::::::::::::::::::::::::::SSSSSSSFFF::#  z -5.00
#  FFFSSSSSSS PPPP                     PPPP SSSSSSSFFF  #  z -4.75
#  FFFSSSSSSS PPPP                     PPPP SSSSSSSFFF  #  z -4.50
#  FFF        PPPP       BBBBBBB       PPPP        FFF  #  z -4.25
#   3                    BBBBBBB                        #  z -4.00
#                        BBBBBBB                        #  z -3.75
#                        BBBBBBB                        #  z -3.50
#                  DDDDDDDDCCCDDDDDDDD                  #  z -3.25
#                  DDDDDDDDCCCDDDDDDDD                  #  z -3.00
#                  DppppttttDttttppppD                  #  z -2.75
#                  DppppttttDttttppppD                  #  z -2.50
#                  DppppttttDttttppppD                  #  z -2.25
#:::::::::::::::::::::::::::::::::::::::::::::::::::::::#  z -2.00
#                                                       #  z -1.75
#::::::::::                                             #  z -1.50
#     XXXX:DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD::::::::::#  z -1.25
# FFFFXXXX:DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD     FFFF #  z -1.00
# FFFFXXXX:DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD     FFFF #  z -0.75
# FFFFXXXX:DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD     FFFF #  z -0.50
#     XXXX:DDDDDDDDDDDDDDDDWWWDDDDDDDDDDDDDDDD^^^^  2   #  z -0.25
#     XXXX::::::::::::::::::::::::::::::::::::::::::::::#  z  0.00
|         :        :~~~~~~~~~~~~~~~~~:::::::::::::::::::#  z  0.25
|         :        :~~~~~~~~~~~~~~~~~                   #  z  0.50
|         :        :~~~~~~~~~~~~~~~~~                   #  z  0.75
|         :        :~~~~~~~~~~~~~~~~~                   #  z  1.00
|         :        :~~~~~~~~~~~~~~~~~                   #  z  1.25
|         :        :~~~~~~~~~~~~~~~~~                   #  z  1.50
#         :        :~~~~~~~~~~~~~~~~~                   #  z  1.75
#         :        :~~~~vvvsssvvv~LL~                   #  z  2.00
#         :        :~~~~vvvsssvvv~LL~                   #  z  2.25
#         :        :~~~~vvvsssvvv~LL~                   #  z  2.50
# LLL     :        :~~~~~~~~~~~~~~~~~                   #  z  2.75
# LLL     :        :~~~~~~~~~~~~~~~~~                   #  z  3.00
# LLL 1   :        :                    4               #  z  3.25
# PPPP    :        :                               PPPP #  z  3.50
# PPPP    :        :                               PPPP #  z  3.75
# PPPP    :        :                               PPPP #  z  4.00
# PPPP    :        :                               PPPP #  z  4.25
```

| Key | Piece | Key | Piece |
| --- | --- | --- | --- |
| `D` | desk (FUR-01): the four checkpoint-counter desks (z -1.20 to -0.09) and the two station desks, turned 180° (z -3.26 to -2.15) | `W` | work order (PRP-01 job card) on the counter ledge |
| `C` | copy dial (UI-02, COPIES) on the station's back ledge | `t` | copy trays 1-4 (PRP-02) |
| `p` | page stacks 1-12 (PRP-02), six at each end of the station | `B` | INVOICE board (UI-01) |
| `X` | delivery cart (OBS-02) blocking the west gap | `^` | side entrance (the counter's east gap, open) |
| `F` | filing cabinet (gate cabinets at the side walls; records cabinets in the back corners) | `S` | records storage shelf |
| `P` | floor planter | `L` | floor lamp |
| `v` | waiting chair (visitor chair, facing the counter) | `s` | waiting side table |
| `~` | rug | `:` / digit | zone outline / zone number |

## Zones

| Zone | Job | Anchor | Contents | Extent |
| --- | --- | --- | --- | --- |
| 1 Arrival and blocked gate | where the player steps out of the lift and sees the short way in blocked; the cart came up in the lift and was left in the nearest gap | the lift (wall feature) and the west gate cabinet | lift landing (kept clear), west gate cabinet, delivery cart in the west gap, arrival floor lamp (accent), front-left planter | x -6.85 to -4.50, z -1.50 to 4.45 |
| 2 Checkpoint counter | divides the public side from accounts; the client's work order is handed in here; its east end is the side entrance | the four-desk counter across the room | four desks, work order on the ledge at the centre line, east gate cabinet, side entrance gap | x -4.45 to 6.85, z -1.30 to 0.00 |
| 3 Accounts office (focal) | the station where copies are set and pages laid out, the invoice board that bills them, and the records behind | the two station desks in front of the INVOICE board, on the centre line | station desks, copy dial, 4 trays, 12 page stacks, INVOICE board, back planters, records shelf and cabinet in each back corner | x -6.85 to 6.85, z -5.05 to -2.10 |
| 4 Client waiting | clients wait facing the counter for their invoice | the rug on the centre line | rug, two waiting chairs (accent) either side of a side table with a folder, floor lamp, front-right planter | x -2.15 to 6.85, z 0.15 to 4.45 |

## Layout

Group origins are world positions under a new `Props` node (Node3D at the origin). Child positions are relative to their group, and the world footprint follows in brackets where it helps. "Turn" is the Y rotation. A 90° turn points a scene's +Z face to world +X, and a -90° turn points it to -X.

| Group | Piece | Scene or model | Asset ID | Purpose | Position | Footprint (world) | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Checkpoint` (0, 0, -0.70) | `Desk1`-`Desk4` | `office_desk.tscn`, native finish | FUR-01 | the checkpoint counter; ledges face the public side | (-3.30, 0, 0), (-1.10, 0, 0), (1.10, 0, 0), (3.30, 0, 0) | x -4.39 to -2.21, -2.19 to -0.01, 0.01 to 2.19, 2.21 to 4.39; z -1.20 to -0.09 | 0° | ledge +Z | yes |
| | `WorkOrder` | `job_card.tscn` (new scene, see Missing), **scale 2.0**, leaning back 40°, `Title` "WORK ORDER", `Text` "COPIES" over "3" on two lines (see Finishes) | PRP-01 | C4's work order, handed in on the counter ledge on the centre line | (0, 1.348, 0.375) | x -0.26 to 0.26, base z -0.36 to -0.28, top edge leans back to about z -0.81 at y 1.92; across the Desk2/Desk3 joint, as floor 6's TOTAL | 0°, then tilted back 40° about X | +Z, tipped 40° up toward the camera | no |
| | `GateCabinetWest` | `filing_cabinet.tscn`, native finish, labels empty | STO-01 decor | closes the counter line at the left wall and bounds the west gap | (-6.25, 0, 0) | x -6.65 to -5.80, z -1.07 to -0.33; 0.07 off the `Left07` pilaster foot | 90° | +X | yes |
| | `GateCabinetEast` | the same | STO-01 decor | closes the counter line at the right wall and bounds the side entrance | (6.15, 0, 0) | x 5.70 to 6.55, z -1.07 to -0.33; 0.05 off the heater cover | -90° | -X | yes |
| `Obstacle` (0, 0, 0) | `Cart` | `office_cart.tscn` (see Missing), `office_cart_load` hidden | OBS-02 | the delivery cart parked in the west gap, just out of the lift | (-5.10, 0, -0.65) | x -5.61 to -4.62, z -1.36 to -0.05 (turned bounding box); lanes 0.19 and 0.22 between collision boxes | 12° (obstacle, deliberately askew) | handle to the back (-Z, as modelled), as if pushed from the lift landing | yes |
| `Station` (0, 0, -2.65) | `StationDeskLeft`, `StationDeskRight` | `office_desk.tscn`, native finish | FUR-01 | the clerk's station; turned so the work top faces the camera and the raised ledge is at the back | (-1.10, 0, 0), (1.10, 0, 0) | x -2.19 to -0.01 and 0.01 to 2.19; z -3.26 to -2.15; work top z -2.15 to -2.79 | 180° | work top +Z | yes |
| | `CopyDial` | `numeric_counter.tscn`, `Text` "0", plus a flat `Caption` "COPIES" | UI-02 | the copy dial (C1, C2, C4), on the back ledge on the centre line | (0, 1.324, -0.375) | x -0.43 to 0.43, z -3.19 to -2.86, top y 1.88 | 0° (the dial is not turned with the desks) | +Z | no |
| | `Tray1`-`Tray4` | `paper_tray.tscn` | PRP-02 | the copy trays: one per copy (C1, C2, C4) or one per box (C3) | (-1.00, 0.93, 0.15), (-0.35, 0.93, 0.15), (0.35, 0.93, 0.15), (1.00, 0.93, 0.15) | x -1.25 to -0.75, -0.60 to -0.10, 0.10 to 0.60, 0.75 to 1.25; z -2.70 to -2.30; 0.15 apart, 0.20 across the centre | 0° | rim -Z | no |
| | `Tray1Label`-`Tray4Label` | `Label3D` "1"-"4", flat (-90° about X) | - | numbers each copy tray, in the 0.15 m strip between the trays and the desk front | (-1.00, 0.95, 0.42) ... (1.00, 0.95, 0.42) | world z -2.23 | 0° | up, reads from +Z | no |
| | `Page1`-`Page6` | `paper_stack.tscn`, **scale 1** | PRP-02 | page stacks, west block: front row 1-3 from the centre outward, back row 4-6. A stack put into a tray is piled, 0.05 m per stack (the mock-up shows two piled in tray 1) | x -1.40, -1.70, -2.00; front row z 0.25, back row z 0.00; y 0.93 | x -2.12 to -1.28; z -2.49 to -2.30 and -2.74 to -2.55; 0.07 apart; 0.03 from tray 1; 0.05 inside the work top's end (x -2.16) | 0° | up | no |
| | `Page7`-`Page12` | the same | PRP-02 | east block, mirrored: front row 7-9, back row 10-12 | x 1.40, 1.70, 2.00; rows as above | x 1.28 to 2.12 | 0° | up | no |
| `InvoiceDisplay` (0, 0, -3.85) | `InvoiceBoard` | `display_board.tscn`, `Text` "INVOICE" (Editable Children, as on floors 4 and 7) | UI-01 | the invoice display: shows the pages billed or the total (C1-C4), a backdrop to the station | (0, 0, 0) | x -0.91 to 0.91, z -4.30 to -3.52; 0.26 behind the station desks; top y 2.79 | 0° | +Z | yes |
| `Planters` (0, 0, 0) | `PlanterBackLeft`, `PlanterBackRight` | `floor_planter.tscn`, scale 1 | decor | frame the board, the station and the floor board symmetrically, at the back pilasters (R2) | (-3.10, 0, -4.55), (3.10, 0, -4.55) | foliage x ±(2.76 to 3.45), z -4.90 to -4.21 | 0° | - | yes |
| | `PlanterFrontLeft`, `PlanterFrontRight` | the same | decor | frame the open front corners on solid wall (zones 1 and 4) | (-6.15, 0, 3.90), (6.15, 0, 3.90) | foliage x ±(5.80 to 6.50), z 3.55 to 4.24 | 0° | - | yes |
| `RecordsWest` (-4.85, 0, -4.65) | `Shelf` | `storage_shelf.tscn` | STO-01 decor | archived invoices under the banner and clock | (0, 0, 0) | x -5.64 to -4.06, z -4.96 to -4.34; 0.62 from the back-left planter's foliage | 0° | +Z | yes |
| | `Cabinet` | `filing_cabinet.tscn`, native finish, labels empty | STO-01 decor | records cabinet beside the shelf | (-1.20, 0, 0.10) | x -6.42 to -5.68, z -4.95 to -4.10; 0.04 from the shelf; 0.08 clear of the corner pilaster foot | 0° | +Z | yes |
| | `Folder` | `file_folder.tscn` | decor | a kraft folder on shelf 2 | (-0.35, 0.67, 0) | x -5.46 to -4.94; top y 1.07, under shelf 3 (1.17) | 0° | +Z | no |
| `RecordsEast` (4.85, 0, -4.65) | `Shelf` | `storage_shelf.tscn` | STO-01 decor | mirrors the west records under the emblem (R6) | (0, 0, 0) | x 4.06 to 5.64, z -4.96 to -4.34 | 0° | +Z | yes |
| | `Cabinet` | `filing_cabinet.tscn` | STO-01 decor | mirror of the west cabinet | (1.20, 0, 0.10) | x 5.68 to 6.42, z -4.95 to -4.10 | 0° | +Z | yes |
| | `Folder` | `file_folder.tscn` | decor | a kraft folder on shelf 3 (a different shelf from the west folder, so the pair is not a copy) | (-0.35, 1.17, 0) | x 4.24 to 4.76; top y 1.57, under shelf 4 (1.66) | 0° | +Z | no |
| `Arrival` (-6.20, 0, 3.00) | `FloorLamp` | `floor_lamp.tscn`, shade `cloth_red` (accent) | decor | lights the lift's corner beside the front-left planter | (0, 0, 0) | x -6.48 to -5.92, z 2.72 to 3.28; 0.12 off the heater cover; 1.02 clear of the lift landing; 0.27 from the planter | 0° | - | yes |
| `Waiting` (0, 0, 1.60) | `Rug` | `rug.tscn`, native `cloth_sage` field | decor | zone 4 anchor on the centre line, in front of the counter | (0, 0, 0) | x -2.04 to 2.04, z 0.24 to 2.96; 0.33 in front of the counter | 0° | - | no |
| | `ChairLeft`, `ChairRight` | `visitor_chair.tscn`, seat overridden `cloth_red` (accent) | decor | clients waiting for their invoice, facing the counter | (-0.75, 0, 0.60), (0.75, 0, 0.60) | x -1.11 to -0.39 and 0.39 to 1.11; z 1.86 to 2.61; seat fronts at z 1.86 with 1.95 m clear to the counter | 180° | -Z (toward the counter) | yes |
| | `SideTable` | `side_table.tscn` | decor | between the chairs | (0, 0, 0.60) | x -0.31 to 0.31, z 1.89 to 2.51; 0.08 from each chair | 0° | - | yes |
| | `Folder` | `file_folder.tscn` | decor | a client's folder on the table | (0, 0.61, 0.60) | top y 1.01 | 0° | +Z | no |
| | `FloorLamp` | `floor_lamp.tscn`, shade `paper_warm` | decor | lights the waiting chairs; adds height right of centre (R6) | (1.65, 0, 0.60) | x 1.37 to 1.93, z 1.92 to 2.48; 0.26 from the right chair | 0° | - | yes |

`FloorObjectConfig.interactive_objects` (built; it holds these 19 entries) uses the format of floors 1, 2, 4 and 5. It takes 19 paths:

- `Props/Checkpoint/WorkOrder`
- `Props/Station/CopyDial`, `Tray1`-`Tray4` and `Page1`-`Page12`
- `Props/InvoiceDisplay/InvoiceBoard`

Decor, the gate cabinets, the obstacle and the planters are not interactive.

### Finishes

- **Copy dial digits:** on this floor's instance, set `Station/CopyDial/Text` `pixel_size` to 0.0035 (the shared scene uses 0.0025). At the shared size, the mock-up camera crop rendered "4" as "/|". At 0.0035, a single digit fills the glass and reads clearly as 4. The digits stay the shared yellow (attention).
- **Puzzle-state variant:** the asset guide's "Godot highlights the incorrect copy count" belongs to the puzzle code and is not modelled. The recommended highlight is the digits' `modulate` set to a lightened theme red, about Color(0.90, 0.45, 0.38), only while C4's faulty value is shown. The highlight is the reason no red decor stands within 4 m of the dial.
- **Captions** (COPIES, tray numbers 1-4) are Fredoka, ink #5a3217, with an ink outline, like floor 7's TOTAL and D1/D2. `COPIES` lies flat on top of the dial housing (dial-local (0, 0.385, 0), -90° about X, `font_size` 48, `pixel_size` 0.0018). It shows in the mock-up as a small ink label above the glass. The tray numbers use floor 7's tray-label size: `font_size` 64, `pixel_size` 0.0018.
- **Work order:** one card, on the counter ledge on the centre line, leaning back so its face tips toward the camera, with two bolder ink labels. The camera looks down at about 60°, so an upright card shows only half its height and its 44-size text was a smudge even in a 4x crop (room-critic, R10 3). Set these in the floor instance only; the shared `job_card.tscn` keeps its defaults:
  - `Props/Checkpoint/WorkOrder` transform, as written in the `.tscn` (row order): `Transform3D(2, 0, 0, 0, 1.532089, 1.285575, 0, -1.285575, 1.532089, 0, 1.348, 0.375)`. In the inspector that is `rotation_degrees` (-40, 0, 0), `scale` (2, 2, 2) and `position` (0, 1.348, 0.375): scale 2.0, turned 0°, then tilted back 40° about X, so the top goes toward -Z. It is raised from y 1.324 to 1.348 because the tilt sinks the body's back bottom edge 23 mm into the ledge. The mock-up measured the lowest mesh vertex at y 1.3006 at 1.324, and at y 1.3246 at 1.348. The top edge leans back over the empty counter top to about z -0.81 at y 1.92, so it stays inside the 0.66 m behind it and lower than the old upright top (y 2.07). Its +Z face now points to (0, 0.643, 0.766); the mock-up read `basis.z` (0, 1.286, 1.532) from this exact string.
  - `Title`: text "WORK ORDER", `font_size` 28, `outline_size` 8, `outline_modulate` = ink Color(0.353, 0.196, 0.09, 1), `pixel_size` 0.0011. It is 0.20 m wide, 0.22 m with the outline, on the 0.26 m card.
  - `Text`: text "COPIES\n3" (two lines), `font_size` 56, `outline_size` 8, `outline_modulate` = ink Color(0.353, 0.196, 0.09, 1), `pixel_size` 0.0011. The block is 0.21 m wide (0.23 m with the outline) and 0.15 m tall. It is centred at y 0.13, so it spans y 0.05-0.21 and stays below the title. On one line, "COPIES 3" at this size would be about 0.27 m and run past the card, so the line break is needed. Size 60 also fits (0.225 m), but "COPIES" then touches the cream face's edges and the "3" breaks up.
  - The outline is the same colour as the ink, so it thickens the strokes and does not make a halo. Outline 6 left the "3" ragged in the crop, close to a "J"; outline 8 makes it a clean 3. Both labels keep the scene's positions on the card face (`Title` (0, 0.262, 0.018), `Text` (0, 0.13, 0.015), card-local) and their +Z facing, so they tilt with the card.
  - The scratch mock-up, with the transform parsed from the string above, confirms it. In the 1600 × 900 camera render the card shows "COPIES" over "3". In the 4x crop "COPIES" reads, and the "3" is clean and cannot be taken for a 2 or an 8. The face also catches more light than the upright card did. The 3 depends on sub-pixel position, so re-render if the position changes. "WORK ORDER" sits on the darker band under the clip and stays hard to read. That is acceptable, because it is only a heading and the C4 value is the line that has to read.
  - The text always reads 3, because the work order is the reference the player compares against. The puzzle UI should still repeat it (see Decisions).
  - `test_floor_08_props.gd` pins the old values, so whoever applies this must update it too: position (0, 1.348, -0.325), facing (0, 0.642788, 0.766044), and `Text` "COPIES\n3".
- **Invoice board:** `Text` "INVOICE" at start. The puzzle sets the page count or total per challenge, for example "INVOICE\nPAGES 8".
- **Accent cloth:** the arrival lamp's shade (`cloth_sage` surface) and both waiting chairs' seats (`cloth_terracotta` surface) get a floor-owned `cloth_red` override, Color(0.71, 0.36, 0.31), which is the theme trim. In the mock-up camera render they sampled at hue 11-13° and saturation 0.72-0.75, a brick red slightly redder than the desks' wood (hue 19-20°). If the set-dresser wants more separation, darken toward (0.62, 0.30, 0.27) and re-render. Do not go more saturated, or the chairs will start to read as the error colour. The waiting lamp uses `paper_warm`, as on floors 4 and 7, so sage does not become a second accent.
- **Cart load:** on the `Cart` instance, hide `office_cart_load`, as floors 5 and 7 do. Its kraft boxes would read as C3's boxes, and its teal folders would add teal, which means information.
- **Desks, cabinets and shelves** keep their native finishes. The desks' warm wood matches the orderly office; the cabinets' sage reads as grey-green neutral under this light.

### Routes and clearances

A script checked the footprints from the Layout table for overlaps and found none. Every gap under 0.4 m is within a group or is a deliberate wall offset.

| Route or check | Result |
| --- | --- |
| Lift out | from the landing (x -6.85 to -5.45, z 0.10 to 1.70) east along the public side: 1.95 m between the counter's front (z -0.09) and the waiting chairs (z 1.86); the rug is flat |
| Blocked direct route (the obstacle) | the west gap between `GateCabinetWest` (x -5.80) and `Desk1` (x -4.39) is 1.41 m when clear. With the cart in it, the lanes between collision boxes are 0.19 m (cabinet side, -5.80 to -5.609) and 0.22 m (desk side, -4.614 to -4.395), too narrow for anyone. The gap is 0.43 m north of the lift landing, the shortest way into accounts |
| Side entrance (open route) | the east gap between `Desk4` (x 4.39) and `GateCabinetEast` (x 5.70): 1.31 m wide. North of it, the back-right floor is open to the staff aisle |
| Staff aisle | between the counter's back (z -1.20) and the station's front (z -2.15): 0.95 m, the full counter length. The player stands here to work at the station |
| Station surroundings | desk ends (x ±2.19) to the back planters' foliage (±2.76): 0.57 m; to the records shelves (±4.06): 1.87 m. The board stands 0.26 m behind the desks as one group, with nobody walking behind it |
| Groups apart | counter to station 0.95; counter to waiting chairs 1.95; records shelves to back planters 0.62; board to back wall 0.75; arrival lamp to lift landing 1.02; west gate cabinet to lift landing 0.43 |
| Gaps within groups | desks 0.02; trays 0.15 (0.20 across the centre line); stacks 0.07 across, 0.06 between rows; stacks to trays 0.03; shelf to cabinet 0.04; chair to table 0.08; lamp to chair 0.26; lamp to planter 0.27 |
| Wall offsets | gate cabinets 0.07 (pilaster foot) and 0.05 (heater cover); records shelves and cabinets 0.09 off the back wainscot |
| Clear floor | about 25 m² of furniture on about 130 m², so roughly 80% stays clear (rugs counted as clear) |

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four zones, each with one job and one anchor: the lift and west gate (arrival and obstacle), the counter (checkpoint), the station in front of the board (focal), and the rug (waiting). The outlines do not overlap. The back-right floor stays open as the visible way in | 4 |
| R2 Focal point | The station is on the centre line under the floor board. The work order, copy dial, INVOICE board and floor board line up down the middle, with the trays and page blocks mirrored about it. The back planters and the two records corners frame it symmetrically. Nothing tall stands between it and the camera: the work order leans back over 0.66 m of empty counter top and its top edge is lower than when upright (y 1.92) | 5 |
| R3 Alignment | Everything is square (0°, 90°, -90° or 180°) except the cart, which is the obstacle and is meant to look parked. Every world position is on the 0.05 m grid, except the anchor heights 1.324 taken from the desk. Desks share one line, trays are evenly spaced, and stacks sit on a regular grid | 5 |
| R4 Groupings | The counter carries the work order and ends in gate cabinets. The station carries the dial, trays and stacks, with the board as its backdrop. Each shelf has a cabinet and a folder, and the waiting chairs have a rug, a table and a lamp. The station has no chair, because a chair would block the 0.95 m staff aisle and the player stands there (see Decisions) | 4 |
| R5 Clearance | Every route is at least 0.95 m (the side entrance is 1.31 m), groups are at least 0.43 m apart, and wall pieces sit 0.05 to 0.09 m off the wall. The only exception is the blocked west gap, which is the obstacle | 4 |
| R6 Balance | Tall pieces alternate across the view: a records shelf and cabinet in each back corner, the board in the middle, the gate cabinets at both side walls, the cart left of centre, and lamps front-left and right of centre with planters in all four corners. The left side carries slightly more because of the cart | 4 |
| R7 Restraint | About 80% of the floor is clear. Small decor per zone: zone 1 has a lamp and a planter (2); zone 2 is bare apart from the counted work order, so it reads; zone 3 has two back planters and two folders (4); zone 4 has a folder, a lamp and a planter (3). No decor repeats a tray, stack, job card, token or display | 4 |
| R8 Palette | Everything uses the kit's warm wood, kraft, cream paper, brass and cloth on the theme's warm cream and tiles. There is one accent, the discrepancy red, used three times (two chair seats and the arrival lamp shade), all far from the dial so that the dial's red highlight keeps the meaning "error" | 4 |
| R9 Storytelling | The render reads as "a checkpoint counter in front of an accounts desk with copy trays, an invoice board and clients waiting". The cart stands in the gap right beside the lift it came out of | 5 |
| R10 Readability | Every label faces +Z: WORK ORDER, COPIES, tray numbers and INVOICE. No small prop is behind a ledge (verified in the mock-up crop). The floor board, banner, clock and emblem are fully visible. The work order leans back 40° toward the camera, and its "COPIES" over "3" is set at 56 with an 8 ink outline. It reads in the 4x crop of the 1600 × 900 camera render, where the upright 44-size line was a smudge (room-critic, R10 3). Its small "WORK ORDER" heading stays hard to read at that distance | 4 |

## Missing models

No new GLB is needed. Both missing pieces are object scenes for GLBs that already exist in `features/world/assets/objects/`.

### GLBs without an object scene (build the scene only)

Build each one like the existing scenes: a `Model`, plus `Body/Collision` with one `BoxShape3D` around the mesh bounds for furniture, plus an optional `Text`. Add it to `features/world/scenes/objects/objects.txt` and to the asset guide's "Object scenes" table.

| GLB | Scene | Who | Build notes |
| --- | --- | --- | --- |
| `job_card.glb` (PRP-01, 0.26 × 0.38 × 0.04, kraft body, cream face, brass clip; `job_card_label_anchor` and `job_card_title_anchor`) | `job_card.tscn` | interactive: interactables-artist | `Model`, plus two `Label3D`s in Fredoka, ink #5a3217, empty, facing +Z: `Title` at `job_card_title_anchor` (0, 0.262, 0.012) with `font_size` 26 and `pixel_size` 0.0011, and `Text` at `job_card_label_anchor` (0, 0.13, 0.009) with `font_size` 44 and `pixel_size` 0.0011. At these sizes, "WORK ORDER" and "COPIES 3" fit the 0.26 m card (checked in the mock-up). It has no collision, because it is a small prop on furniture. The scene is shared, so it suits any floor's job cards |
| `office_cart.glb` (OBS-02, 0.51 × 0.90 × 0.79, two decks and a brass handle) | `office_cart.tscn` | decor / obstacle: environment-artist | Exactly as briefed in `floor_07_stock_reconciliation.md`, "Missing models": `Model` plus `Body/Collision`, a `BoxShape3D` of 0.51 × 0.90 × 0.79 at (0, 0.445, -0.037), with no `Text`. Leave `office_cart_load` visible in the shared scene; floors 7 and 8 hide it on their instances. Build it once for both floors |

### New model

None.

## Decisions and open questions

| Topic | Conflict or gap | Recommendation |
| --- | --- | --- |
| "Use the side entrance" | The shell has no side door: the lift is the only opening and every other wall gap is a window. | Read "side entrance" as the checkpoint counter's east gap, the far end of the counter from the lift. Do not add a door to the shell. If a real side door is wanted later, that is a room-shell change for the environment-artist, and this layout would still work with the door at the right wall near z -0.7 |
| Why a full-width counter | The guide says the cart *blocks* the direct route, where floor 7's only narrows one. A cart on open floor blocks nothing. | Keep the four-desk counter wall to wall, with gate cabinets at both ends, so the accounts side has exactly two ways in: the west gap (blocked) and the east gap (open). The counter uses FUR-01 only, which is the one furniture asset in floor 8's row |
| Station desks turned 180° | The desk model's raised ledge is the visitor side (+Z). At 0°, the mock-up showed the ledge hiding the work top, and so the trays and stacks, from the camera. | Turn the two station desks 180°. The work top faces the camera, and the ledge at the back becomes the dial's stand. The barrier desks stay at 0°, ledges toward the public |
| C2 has no listed fee or base prop | The props list has no tokens or tiles for `base` and `fee`. | Act out the fee × 3 as three trays with two stacks each, the dial reading 3, and show the base 10 and the total 16 on the invoice board. That adds no props. The alternative is floor 6's number tokens (PRP-01 is in floor 8's row), but tokens would be a fifth prop type the guide does not list. The puzzle owner should confirm |
| C3 "boxes" | The guide says boxes, but floor 8's assets have no OBS-01 boxes. | Three copy trays stand in for the boxes, as floor 7 used trays. The room has no cardboard box decor, and the cart's load is hidden |
| Cart load | Floor 7's spec says floor 8's cart "can use it with the load shown". | Hide the load. Its kraft boxes would compete with C3's boxes, and its teal folders add the information colour |
| Copy-count highlight | The asset guide asks Godot to highlight the incorrect copy count and forbids an error model. | The puzzle code tints the dial digits red only while C4's faulty 4 is shown. No red decor stands near the dial, so the tint reads as the error |
| Work order legibility | At scale 2.0, the card is about 30 px wide in the camera render. Upright, with 44-size text, its value was a smudge even in a 4x crop (room-critic R10 3). | Fixed in Finishes: the card leans back 40° on the ledge, and the value is set as "COPIES" over "3" at 56 with an 8 ink outline. It now reads in the 4x crop. The puzzle UI (code panel or prompt) should still repeat "COPIES 3" when the player reads the work order. Do not scale the card past 2.0, or it starts to look like a sign. Do not lean it more than about 45°, or it starts to look like it is lying flat |
| No clerk chair | R4 pairs a desk with its chair, but a chair would block the 0.95 m staff aisle where the player works. | Leave it out, as floor 7's work tables have no chairs. The station is a standing counter |
| Page stacks at scale 1 | The usual prop scale is 1.5. | Scale 1 lets twelve stacks fit on the station's work top. Stacks put into a tray pile up (up to four, 0.20 m, for C3), because a tray is not big enough for 2 × 2 (0.46 × 0.38 against the tray's 0.50 × 0.40 outer size). Floor 7's cards set the scale-1 precedent |
| Heater covers | Floor 7 hides them; floor 8 keeps them. | Keep them visible (the shell's default). Every piece clears them by at least 0.05 m |
