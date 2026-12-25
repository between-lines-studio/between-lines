# Floor 7: Stock Reconciliation, room layout

| | |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_07_stock_reconciliation.tscn` (built: shell, theme, lighting, camera and the `Props` node with all the groups in Layout) |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`, `HeaterCovers` hidden on this floor), `lighting_cloudy.tscn` (`LightingCloudy`: flat grey daylight, warm lamps), `PreviewCamera` (keep as is). No `Flicker` on this floor |
| Theme | `features/world/resources/office/themes/floor_07_stock_reconciliation.tres` (walls pale grey #d9ddd8, grey tiles #858985 / #727672, grout #494b49, trim green #769269) |
| Concept | "A stock reconciliation desk": stock cards wait on the records table beside the lift. They are counted into colour-coded bins and two delivery trays at the central reconciliation table, which reuses Floor 4's bins. The table's green TOTAL display and the running-total board on the back-left wall have to agree. A maintenance cart parked in the wall aisle narrows the short way round the records table |
| Status | Approved and built |

## Story

A grey stockroom office where stock cards are taken from the records table by the lift, counted into the bins and delivery trays on the central reconciliation table, and checked on its green TOTAL display against the running-total board.

**Accent colour:** green, from the theme's `theme_trim` #769269. Green means success, and this floor is about totals that finally agree. It appears three times: the `cloth_sage` #789278 rug in front of the reconciliation table, the green digits of the TOTAL display (the asset guide's required "green total display"), and the `paint_sage_dark` filing cabinet on the right wall. The floor lamps' default `cloth_sage` shades are overridden to `paper_warm`, as on floor 4, so they do not add a fourth green. The planters' leaves, and the board's chalkboard `board_green`, are not counted, as on floors 4 and 5.

## Challenge walkthrough

| Step | Guide line | Props used | Positions (world) | Starting state |
| --- | --- | --- | --- | --- |
| obstacle | "A maintenance cart narrows one aisle. Use the route around the records table." | `Obstacle/Cart` (OBS-02) parked slightly askew in the wall aisle between the left wall and the records table, just north of the lift. The lane left beside it is about 0.52 m. The open route runs round the records table's east side (1.66 m) | cart x -6.32 to -5.40, z -1.99 to -0.72 | always in place |
| C1 `total = 0`, `+ 4`, `+ 3` | "Start at zero, add four, then add three. Run and compare the running total" | `RunningTotal/DisplayBoard` "RUNNING TOTAL" (UI-01) shows the running total. The two deliveries go into `ReconTable/DeliveryTray1` "D1" (four cards) and `DeliveryTray2` "D2" (three cards) (PRP-02), using `RecordsTable/StockCard1`-`10` (PRP-01). `ReconTable/TotalCounter` (UI-02, green) shows 7 | board (-5.00, 0, -4.50); trays (-1.35, 0.93, -2.40) and (1.35, 0.93, -2.40); counter (0, 0.93, -2.40) | trays empty; board shows 0; counter "0" |
| C2 `stock = 10`, `used = 3`, `left = stock - used` | "Set ten stock tokens, remove three, Run, and Check" | ten stock cards into `ReconTable/StockBin` "S"; three of them moved to `UsedBin` "U" (STO-02); `left` on the TOTAL counter | S (0.90, 0.94, -1.80); U (0, 0.94, -1.80) | bins empty |
| C3 `boxes = 2`, `items_per_box = 3`, `extra = 1` | "Count the grouped items, add the extra item, then Run and Check" | the two delivery trays are the two boxes, three cards in each; one card goes into `ExtraBin` "E" | trays as above; E (1.80, 0.94, -1.80) | trays and bin empty (see Decisions) |
| C4 `base = 5`, `copies = 2`, `used = 3` | "Multiply the base by the copy count, subtract the used amount" | `RecordsTable/NumberToken1`-`3` read "5", "2" and "3". They go into `BaseBin` "B", `CopiesBin` "C" and `UsedBin` "U", and the result appears on the TOTAL counter | B (-1.80, 0.94, -1.80); C (-0.90, 0.94, -1.80); U as above; tokens (-5.02 / -4.70 / -4.38, 0.93, 0.10) | bins empty; tokens on the records table |

The reconciliation table is symmetric about the room's centre line:

- The green TOTAL display sits on the centre line at the back of the table.
- A delivery tray stands on each side of it.
- The five bins run in a row along the front edge, 0.9 m apart, with `UsedBin` on the centre line in front of TOTAL.
- From left to right the bins read B, C, U, S, E, so C4's three bins come in formula order (`base`, `copies`, `used`), and C2's two bins (S, U) sit side by side.
- The rug in front of the table marks where the player stands.

**Counts.** Each counted prop has the largest count any challenge needs:

- 10 stock cards (C2; they also cover C1's 4 + 3 and C3's 7)
- 3 number tokens (C4)
- 2 delivery trays (C1 and C3)
- 5 bins
- 1 board
- 1 TOTAL display

No decor on this floor is a flat cream card, a tray, a bin, a number or a cardboard box. C3 counts `boxes`, so, as on floor 5, the room has no box decor: the rack holds kraft file folders, not boxes, and the cart's built-in load (kraft boxes and teal folders that look like stock cards) is hidden (see Finishes). The only paper decor is kraft file folders, one at the board's foot and two on the rack.

## Sources

| Source | What it requires |
| --- | --- |
| `floor-challenge-guide.md`, Floor 7 (lines 339-396) | Objective: resolve mismatched office totals. Concept: arithmetic integration, with no new concept. Props: running-total board, delivery trays, stock cards. Obstacle: a maintenance cart narrows one aisle; use the route around the records table. C1-C4 each expect 7 (as in the walkthrough) |
| `floor-asset-guide.md`, floor 7 row | Theme: "grey work area with green accents". Assets: ENV-01 (shell), FUR-03 (work table), STO-01 (shelf and filing cabinet), STO-02 (bins and open rack), PRP-01 (cards and tokens), PRP-02 (trays), UI-01 (board), UI-02 (total display). Material and label variant: "reuse Floor 4 bins with a green total display". C1 running total; C2 stock used; C3 boxes and extras; C4 base, copies and used. Obstacle: "Reuse OBS-01 boxes and OBS-02 cart" |
| `floor-asset-guide.md`, "Object scenes" | Floors place object scenes, never GLBs. Each scene is a `Model`, plus `Body/Collision` (one `BoxShape3D`) for furniture, plus an optional `Text`. Small props on furniture, and flat decor, have no collision. A per-floor finish is a surface override on the floor's own instance |
| `interior-style-guide.md` | R1-R10. Decor kit: rug, low and side tables, floor lamp, paper, boxes, shelves and cabinets against walls. Paper and trays are puzzle props here, so the only paper decor is one kraft folder |
| `floor_04_supply_counter.md` | The shared `bin_*` materials in `features/world/resources/office/materials/` (`bin_brass`, `bin_sky`, `bin_terracotta`, `bin_plum`, `bin_charcoal`, `bin_navy`, `bin_stone`), which floor 7 reuses. Also the bin `Text` letter plus flat `Caption` style, the TOTAL caption, the `paper_warm` lamp-shade override, and the open rack under the emblem (its two boxes are replaced by folders here, because C3 counts boxes) |
| `floor_05_copy_prep.md` | Group convention (groups at scale 1, world positions; prop children at scale 1.5), the two `work_table`s end to end on the centre line, the obstacle "narrows" with a lane of about 0.5 m, and the hidden cart/trolley load |

## Room measurements

Measured with `tools/world/measure_room.gd -- 7` and `measure_objects.gd`, and checked against renders of the empty room and of a scratch mock-up of this layout (not in the repository). Units are metres. +Y is up, -Z is the back wall and +Z is toward the camera. The arched shell is the same as on floors 4 and 5.

| Item | Measurement |
| --- | --- |
| Floor | tiles x -7.14 to 7.14, z -5.24 to 4.44. Usable floor between the side wainscots x ±6.85 (this floor hides `HeaterCovers`, so the side walls are clear to the wainscot), the back wainscot z -5.05 (back pilaster feet to z -4.92) and the open front edge z 4.45: about 13.7 × 9.5 m |
| Lift | left wall, opening z 0.10 to 1.70 (threshold x -7.15 to -6.81), doors at x -7.0. Landing kept clear: x -6.85 to -5.45, z 0.10 to 1.70. Call plate x -6.88 to -6.82, z 1.95 to 2.15, y 1.02 to 1.38 |
| Left-wall gaps | windows, not doors: rear z -3.87 to -1.53 (glass from y 1.14), front z 2.45 to 3.47 (sash glass from y 1.26) |
| Left solid wall | z -5.20 to -3.90 (pilaster `Left08` z -4.75 to -4.25, foot face x -6.72), -1.50 to 0.10 (pilaster `Left07` z -1.10 to -0.60, foot face x -6.72), 1.70 to 2.42, 3.50 to 4.25 |
| Right-wall gaps | windows: z 2.28 to 3.42, -1.57 to 1.17 and -3.82 to -2.68 (glass from y 1.14 to 1.26) |
| Right solid wall | z -5.20 to -3.82 (pilaster `Right06` -4.75 to -4.25), -2.68 to -1.57 (`Right05` -2.38 to -1.88), 1.20 to 2.25 (`Right04` 1.48 to 1.98), 3.45 to 4.25. Pilaster foot face x 6.72 |
| Back wall | solid from y 0 to about 4.2; the back windows (x -5.84 to -4.00 and 4.00 to 5.84) start at y 4.39. Pilaster feet x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35, 6.50 to 7.00 (to z -4.92) |
| Back-wall decor | floor board x -2.21 to 2.21, y 1.44 to 4.32 ("FLOOR 7 · STOCK RECONCILIATION", "ARITHMETIC"); company sign above it (y 4.69 to 5.31); department banner "LOBBY & ADMIN" x -6.20 to -3.80, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; lobby emblem x 4.20 to 5.64, y 2.28 to 3.72; back double sconces at the pilasters, y about 2.6 to 3.5 |
| Shell planters and living wall | none (the arched shell has neither) |
| Lighting | cloudy, even grey daylight with warm lamps. The kit's warm wood reads strong orange against the grey tiles (see Decisions) |
| Preview camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. The whole floor is in view, and the back wall shows up to about y 7 |

### Sight-line rule used for every tall piece

From this camera, a piece of height h hides the floor behind it for about h / 1.5 m near the middle of the room. Toward the back wall the rays flatten to about 1.1 rise per metre. A piece hides a point behind it only when its top lies above the ray from the camera (0, 18.99, 9.9) to that point. Each tall piece was checked with that ray:

- **Running-total board** (top of the hanger 2.80 at z -4.50): the ray to the banner's lower edge (y 2.30, z -5.05) passes the board at y 2.92, and the ray to the clock at y 3.53, so both stay in view. In the mock-up render the banner, the clock and the board's two-line title are all readable.
- **Board lamp** (2.12 at x -6.30, z -4.50): it stands under the left back sconce (y 2.6 and up), and the sconce shows above it.
- **Open rack** (2.13, front at z -4.30): the ray to the emblem's base (y 2.28) passes the rack at y 3.14.
- **Back planters** (1.35 at x ±3.10): the rays to the floor board (|x| ≤ 2.21) pass them at |x| ≤ 2.1, inside the planters' inner edge (|x| 2.76), so the floor board is never crossed.
- **Reconciliation table** (0.96): it hides about 0.6 m of empty floor behind it.
- **Bins in front of the TOTAL counter and trays:** the ray to the counter's screen (y about 1.2, z -2.33) passes the U bin's back (z -2.04) at y 1.62, above the bin's rim at 1.28. The ray to a tray floor (y 0.95, z -2.40) passes the bins at y 1.47. So the screen and both trays show over the bins.
- **Cart** (1.35): it stands west of the records table, away from the camera's rays to the cards and tokens. The strip it hides falls on the empty aisle floor and the wainscot.
- **Filing cabinet** (1.67 on the right wall): it hides only the wall and the `Right05` pilaster behind it.

### Object sizes

Native sizes (width × height × depth) come from `measure_objects.gd`. Prop children are placed at **scale 1.5**, as on floors 1, 2, 4 and 5, so the "in room" column is what actually stands in the room. The exceptions:

- the planters (built to size, scale 1)
- the stock cards (scale 1, so that ten fit on the records table)

| Model | Native | In room |
| --- | --- | --- |
| `work_table` | 1.62 × 0.64 × 0.82 (top anchor y 0.62) | 2.43 × 0.96 × 1.23, top y 0.93 |
| `display_board` | 1.22 × 1.86 × 0.52 (stand z -0.30 to 0.22) | 1.83 × 2.80 × 0.78 |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.55 × 0.32 |
| `storage_bin` | 0.31 × 0.23 × 0.33 | 0.47 × 0.34 × 0.49 |
| `paper_tray` | 0.33 × 0.08 × 0.27 | 0.50 × 0.12 × 0.40 |
| `record_card` | 0.23 × 0.31 × 0.02 (upright, origin at the bottom edge; label anchor (0, 0.125, 0.007)) | scale 1, laid flat: 0.23 × 0.02 × 0.31 |
| `number_token` | 0.17 × 0.17 × 0.03 | 0.26 × 0.25 × 0.05 |
| `office_cart` | 0.51 × 0.90 × 0.79 (z -0.43 to 0.36; lower deck top y 0.185, upper deck top y 0.585) | 0.76 × 1.35 × 1.18; decks at y 0.28 and 0.88 |
| `cardboard_box` | not used on this floor (C3 counts boxes; see Decisions) | - |
| `open_rack` | 1.23 × 1.43 × 0.47 (shelf 2 at y 0.577, shelf 3 at 0.998) | 1.84 × 2.14 × 0.70; shelf 2 at y 0.87, shelf 3 at 1.50 |
| `filing_cabinet` | 0.50 × 1.12 × 0.57 | 0.75 × 1.67 × 0.86 |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.57 × 2.12 × 0.57 |
| `rug` | 2.72 × 0.03 × 1.82 | 4.07 × 0.04 × 2.72 |
| `file_folder` | 0.35 × 0.27 × 0.05 | 0.53 × 0.40 × 0.07 |
| `floor_planter` | 0.69 × 1.35 × 0.69 (collision 0.50 × 1.00 × 0.50) | the same |

## Top-down plan

One character is 0.25 m. Character i is centred on x = -7.0 + 0.25 i, so the centre line x 0 falls on a character, and each row's z is printed on the right. The back wall is at the top and the camera side at the bottom. `|` on the left edge is the lift opening. `:` outlines the four zones (the outlines snap to the 0.25 m grid; the real gaps are under "Routes and clearances"). The plan was rasterised by a script from the footprints in the Layout table, so it is to scale. The cart is drawn as its turned bounding box.

```
#########################################################  z -5.12
# :::DDDDDDDDD:::::::::::::::::::::::::::::::KKKKKKKK:::: #  z -5.00
# :LLLDDDDDDDD :PPP                     PPP: KKKKKKKK   : #  z -4.75
# :LLLDDDDDDDD :PPP                     PPP: KKKKKKKK   : #  z -4.50
# :LLLDDDDDDDD :PPP                     PPP: KKKKKKKK   : #  z -4.25
# :       fff  :                           :            : #  z -4.00
# :            :                           :            : #  z -3.75
# ::::::::::::::                           :            : #  z -3.50
#              :                           :            : #  z -3.25
#              :                           :            : #  z -3.00
#              :   TTTTTTTTTTTTTTTTTTTTT   :            : #  z -2.75
# ::::::::::::::   TTTTdddTCCCCCTdddTTTT   :        FFFFF #  z -2.50
# :            :   TTTTdddTCCCCCTdddTTTT   :        FFFFF #  z -2.25
# : MMMMRsssRR :   TTbbbbbbTbbbTbbbbbbTT   :        FFFFF #  z -2.00
# : MMMMRsssRR :   TTbbbbbbTbbbTbbbbbbTT   :        FFFFF #  z -1.75
# : MMMMRsssRR :   TTbbbbbbTbbbTbbbbbbTT   :         LLL: #  z -1.50
# : MMMMRsssRR :     ~~~~~~~~~~~~~~~~~     :         LLL: #  z -1.25
# : MMMMRsssRR :     ~~~~~~~~~~~~~~~~~     :         LLL: #  z -1.00
# : MMMMRsssRR :     ~~~~~~~~~~~~~~~~~     :            : #  z -0.75
# :     RsssRR :     ~~~~~~~~~~~~~~~~~     :            : #  z -0.50
# :     RsssRR :     ~~~~~~~~~~~~~~~~~     :            : #  z -0.25
# ======nnnnnR :     ~~~~~~~~~~~~~~~~~     :            : #  z  0.00
| ======RRRRRR :     ~~~~~~~~~~~~~~~~~     :            : #  z  0.25
| ======RRRRRR :     ~~~~~~~~~~~~~~~~~     :            : #  z  0.50
| ======       :     ~~~~~~~~~~~~~~~~~     :            : #  z  0.75
| ======       :     ~~~~~~~~~~~~~~~~~     :            : #  z  1.00
| ======       :     ~~~~~~~~~~~~~~~~~     :            : #  z  1.25
| ======       :::::::::::::::::::::::::::::            : #  z  1.50
# ======       :                           :            : #  z  1.75
# :            :                           :            : #  z  2.00
# :            :                           :            : #  z  2.25
# :            :                           :            : #  z  2.50
# :LLL         :                           :            : #  z  2.75
# :LLL         :                           :            : #  z  3.00
# :LLL         :                           :            : #  z  3.25
# :PPP         :                           :         PPP: #  z  3.50
# :PPP         :                           :         PPP: #  z  3.75
# :PPP         :                           :         PPP: #  z  4.00
# :            :                           :            : #  z  4.25
					 (open front edge, camera side)          z  4.45
```

| Char | Piece | Char | Piece |
| --- | --- | --- | --- |
| `D` | running-total board (UI-01) | `T` | reconciliation table, two `work_table`s (FUR-03) |
| `L` | floor lamp | `C` | green TOTAL display (UI-02) |
| `f` | file folder at the board's foot | `d` | delivery trays D1, D2 (PRP-02) |
| `R` | records table, `work_table` turned 90° (FUR-03) | `b` | bins B, C, U, S, E (STO-02) |
| `s` | stock cards 1-10 (PRP-01) | `~` | sage rug (accent 1) |
| `n` | number tokens "5", "2", "3" (PRP-01) | `P` | floor planter |
| `M` | maintenance cart, the obstacle (OBS-02) | `K` | open rack with two file folders (STO-02) |
| `=` | lift landing, kept clear | `F` | filing cabinet, sage (STO-01, accent 3) |

## Zones

| Zone | Job | Anchor | Contents | Extent (world) |
| --- | --- | --- | --- | --- |
| 1 Arrival and records | where the player arrives and picks up every counted card and token; the obstacle sits here, where a cart that came up in the lift would be left | the records table, an island turned 90° so its long side runs along the wall aisle | lift landing (kept clear), records table with 10 stock cards and 3 number tokens, the maintenance cart in the wall aisle, front-left floor lamp and planter | x -6.85 to -3.60, z -2.60 to 4.45 |
| 2 Running total | C1's board, where the running total is read | the running-total board under the banner and clock | board "RUNNING TOTAL", floor lamp on its left, a file folder at its foot | x -6.85 to -3.60, z -5.05 to -3.60 |
| 3 Reconciliation table | the focal point: every bin, both delivery trays and the green TOTAL display, on the centre line | the long table (two work tables) in front of the floor board | table, TOTAL display, two trays, five bins, sage rug, two planters at the back pilasters framing the table and the floor board | x -3.45 to 3.45, z -5.05 to 1.40 |
| 4 Stock store | shows where reconciled stock lives, and balances the left side | the open rack under the emblem | open rack with two kraft file folders on shelf 2, the sage filing cabinet on the `Right05` pilaster with a floor lamp beside it, front-right planter | x 3.60 to 6.85, z -5.05 to 4.45 |

## Layout

Every group is a `Node3D` under `Props`, at **scale 1**, and group positions are world positions. Children carry their own scale (1.5 for prop models, 1 for planters, stock cards and the toolbox). "Local" is the child's position inside its group. Because the groups are at scale 1 and unturned, a local offset equals the world offset. The one exception is `Obstacle`, which is turned 8°, so its children's locals are in the cart's frame. Turns are about Y, and +Z faces the camera. A positive turn is counter-clockwise seen from above, so 90° turns a piece's +Z toward +X.

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local | World and footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `RunningTotal` (-5.00, 0, -4.50) | `DisplayBoard` | `display_board.tscn`, `Text` "RUNNING\nTOTAL" (two lines, Editable Children as on floor 4) | UI-01 | C1's running-total board, under the banner and clock | (0, 0, 0) | x -5.92 to -4.09, z -4.95 to -4.17 (0.08 off the back wall under the window) | 0° | +Z | yes |
| | `FloorLamp` | `floor_lamp.tscn`, shade `paper_warm` | decor | lights the board and marks the corner (R4) | (-1.30, 0, 0) | (-6.30, 0, -4.50); x -6.59 to -6.02, z -4.79 to -4.22; 0.10 from the board, 0.14 from the `Left08` and `Back00` pilaster feet | 0° | - | yes |
| | `FileFolder` | `file_folder.tscn` | decor | small item at the board's foot, in front of the easel's front foot (R4, R7) | (0.55, 0, 0.45) | (-4.45, 0, -4.05); x -4.71 to -4.19, z -4.08 to -4.02 | 0° | +Z | no |
| `RecordsTable` (-4.70, 0, -0.80) | `WorkTable` | `work_table.tscn` | FUR-03 | the records table: the island the route goes around, holding every card and token | (0, 0, 0) | x -5.32 to -4.09, z -2.02 to 0.42; top y 0.93; 0.14 east of the lift landing | 90° | long side along Z | yes |
| | `StockCard1`-`StockCard10` | `record_card.tscn` (new scene, see Missing), empty `Text`, **scale 1**, laid flat: -90° about X, so the face is up and the top edge points to -Z | PRP-01 | the stock cards for C1 (4 + 3), C2 (10) and C3 (7) | two columns at x -0.15 (odd numbers) and 0.15 (even numbers). Five rows with card centres at z -1.00, -0.64, -0.28, 0.08 and 0.44; card 1 is back-left, card 10 front-right. Each card's origin (its bottom edge) is 0.155 in front of its centre: y 0.94, z -0.845, -0.485, -0.125, 0.235, 0.595 | centres x -4.85 and -4.55, z -1.80, -1.44, -1.08, -0.72, -0.36; the grid spans x -4.97 to -4.44, z -1.96 to -0.21 (gaps 0.07 across, 0.05 between rows) | 0° | face up, reads from +Z | no |
| | `NumberToken1`-`NumberToken3` | `number_token.tscn`, `Text` "5", "2", "3" | PRP-01 | C4's values: base, copies, used | (-0.32, 0.93, 0.90), (0, 0.93, 0.90), (0.32, 0.93, 0.90) | x -5.02, -4.70, -4.38; z 0.10; 0.28 in front of the last card row | 0° | +Z | no |
| `Obstacle` (-5.85, 0, -1.30), turned 8° | `Cart` | `office_cart.tscn` (new scene, see Missing), `office_cart_load` hidden | OBS-02 | the maintenance cart, parked beside the records table in the wall aisle from the lift, slightly askew (the R3 obstacle exception) | (0, 0, 0) | turned bounding box x -6.32 to -5.40, z -1.99 to -0.72; 0.08 from the records table | 8° (group) | handle toward -Z | yes |
| | `Toolbox` | `toolbox.tscn` (new model and scene, see Missing), scale 1 | decor | makes the cart read as maintenance rather than deliveries (R9) | (0, 0.88, -0.05) | on the upper deck, about (-5.86, 0.88, -1.35) | 0° | handle along the cart | no |
| `ReconTable` (0, 0, -2.10) | `TableLeft`, `TableRight` | `work_table.tscn` | FUR-03 | the reconciliation table, two tables end to end on the centre line | (-1.215, 0, 0), (1.215, 0, 0) | x -2.43 to 2.43 (seam at x 0), z -2.72 to -1.49 | 0° | long side along X | yes |
| | `TotalCounter` | `numeric_counter.tscn`, `Text` "0" in green (see Finishes), floor-owned flat `Caption` "TOTAL" as on floor 4 | UI-02 | the green TOTAL display for C1-C4, on the centre line at the back of the table (accent 2) | (0, 0.93, -0.30) | (0, 0.93, -2.40); x -0.43 to 0.43, z -2.56 to -2.24 | 0° | +Z | no |
| | `DeliveryTray1`, `DeliveryTray2` | `paper_tray.tscn` | PRP-02 | C1's two deliveries (four cards, then three) and C3's two boxes (three cards each) | (-1.35, 0.93, -0.30), (1.35, 0.93, -0.30) | x -1.60 to -1.10 and 1.10 to 1.60, z -2.60 to -2.20; 0.67 clear of TOTAL | 0° | lip +Z | no |
| | `Tray1Label`, `Tray2Label` | floor-owned `Label3D` "D1", "D2", lying flat on the table top (siblings, so they are never covered by cards) | - | names the trays from the camera | (-1.35, 0.932, -0.02), (1.35, 0.932, -0.02) | z -2.12, in the 0.15 m strip between the trays and the bins | -90° about X | up | no |
| | `BaseBin` | `storage_bin.tscn`, `Text` "B", `Caption` "B", `bin_sky` | STO-02 | C4 `base` | (-1.80, 0.94, 0.30) | (-1.80, 0.94, -1.80); x -2.04 to -1.56, z -2.04 to -1.56; 0.39 inside the table's end | 0° | label +Z | no |
| | `CopiesBin` | the same, "C", `bin_plum` | STO-02 | C4 `copies` | (-0.90, 0.94, 0.30) | x -1.14 to -0.66 | 0° | label +Z | no |
| | `UsedBin` | the same, "U", `bin_terracotta` | STO-02 | C2 and C4 `used` | (0, 0.94, 0.30) | x -0.24 to 0.24, on the centre line in front of TOTAL | 0° | label +Z | no |
| | `StockBin` | the same, "S", `bin_brass` (floor 4's S colour) | STO-02 | C2 `stock` | (0.90, 0.94, 0.30) | x 0.66 to 1.14 | 0° | label +Z | no |
| | `ExtraBin` | the same, "E", `bin_stone` (floor 4's E colour) | STO-02 | C3 `extra` | (1.80, 0.94, 0.30) | x 1.56 to 2.04 | 0° | label +Z | no |
| | `Rug` | `rug.tscn`, native `cloth_sage` field | decor | where the player stands at the table; zone anchor and accent 1 | (0, 0, 2.05) | (0, 0, -0.05); x -2.04 to 2.04, z -1.41 to 1.31; 0.07 in front of the table | 0° | - | no |
| `Planters` (0, 0, 0) | `PlanterBackLeft`, `PlanterBackRight` | `floor_planter.tscn`, scale 1 | decor | frame the reconciliation table and the floor board symmetrically, at the back pilasters (R2) | (-3.10, 0, -4.55), (3.10, 0, -4.55) | pot x ±(2.85 to 3.35), z -4.80 to -4.30 (0.12 from the pilaster feet); foliage x ±(2.76 to 3.45) | 0° | - | yes |
| | `PlanterFrontLeft`, `PlanterFrontRight` | the same | decor | frame the open front corners on solid wall (zones 1 and 4) | (-6.20, 0, 3.85), (6.20, 0, 3.85) | foliage x ±(5.85 to 6.55), z 3.50 to 4.20 | 0° | - | yes |
| `StockStore` (4.90, 0, -4.65) | `OpenRack` | `open_rack.tscn` | STO-02 | stock shelving under the emblem, as on floor 4 | (0, 0, 0) | x 3.98 to 5.82, z -5.00 to -4.30; 0.54 from the back-right planter's foliage | 0° | +Z | yes |
| | `RackFolder1`, `RackFolder2` | `file_folder.tscn` | decor | a stocked records shelf at eye level, both on shelf 2 (no boxes: C3 counts boxes) | (-0.41, 0.87, 0), (0.41, 0.87, 0) | x 4.23 to 4.76 and 5.04 to 5.57; tops y 1.27, under shelf 3 (1.50); 0.28 apart | 0° | +Z | no |
| `RecordCabinet` (6.25, 0, -2.10) | `FilingCabinet` | `filing_cabinet.tscn`, native `paint_sage_dark`, labels empty | STO-01 | the records' cabinet, on the solid wall section in front of the `Right05` pilaster, so no window glass is covered (accent 3) | (0, 0, 0) | x 5.80 to 6.66, z -2.48 to -1.73; back 0.07 from the pilaster foot | -90° | drawers -X (into the room) | yes |
| | `FloorLamp` | `floor_lamp.tscn`, shade `paper_warm` | decor | lights the cabinet; gives the right-hand middle some height (R6) | (0, 0, 0.90) | (6.25, 0, -1.20); x 5.97 to 6.54, z -1.49 to -0.92; 0.24 from the cabinet | 0° | - | yes |
| `ArrivalCorner` (-6.25, 0, 2.95) | `FloorLamp` | `floor_lamp.tscn`, shade `paper_warm` | decor | lights the lift's corner beside the front-left planter | (0, 0, 0) | x -6.54 to -5.97, z 2.67 to 3.24; 0.97 clear of the lift landing and the call plate | 0° | - | yes |

`FloorObjectConfig.interactive_objects` (currently empty), in the format floors 1, 2, 4 and 5 use. There are 22 paths:

- `Props/RunningTotal/DisplayBoard`
- `Props/ReconTable/TotalCounter`, `DeliveryTray1`, `DeliveryTray2`, `BaseBin`, `CopiesBin`, `UsedBin`, `StockBin` and `ExtraBin`
- `Props/RecordsTable/StockCard1`-`10` and `NumberToken1`-`3`

Decor, the obstacle and the planters are not interactive.

### Finishes

- **Green total display:** this is the floor-7 material and label variant. Set `ReconTable/TotalCounter/Text` `modulate` to Color(0.56, 0.82, 0.46) (#8fd175), in place of the shared scene's yellow. That is a lightened theme trim, so it reads on the dark `screen_dark` glass, and the model is unchanged. The `Caption` "TOTAL" stays in floor 4's ink style. If the set-dresser finds the digits too pale under the cloudy light, tune toward the theme trim #769269 by re-rendering, but keep it clearly green, never teal.
- **Bins:** set `surface_material_override/0` on each bin's `storage_bin_body` to the shared `.tres` named in the Layout. The letters use floor 4's `Text` plus flat `Caption` at bin-local (0, 0.26, 0), -90° about X, in ink. All five bins are light or mid colours, so none needs floor 4's cream fill.
- **Captions** (TOTAL, bin letters, D1 and D2) are Fredoka, ink #5a3217, with an ink outline. They follow floors 2 and 4. `Tray1Label` and `Tray2Label` are smaller so they fit the 0.15 m strip between the trays and the bins: `font_size` 64, `pixel_size` 0.0018, `outline_size` 10, which gives a cap height of about 0.08 m. From the camera they read through the 0.42 m gaps between the bins; the set-dresser confirms this in the render and, if the bins cut them, moves both labels onto the tray floors at the trays' `paper_tray_label_anchor` instead.
- **Lamp shades:** all three lamps use a floor-owned `paper_warm` override, as on floor 4.
- **Cart load:** on the `Cart` instance, hide `office_cart_load`, as floor 5 hid the trolley's load. Its kraft boxes and teal folders would read as extra stock cards and add teal, which means information.
- **Stock cards:** each card's `Text` (at `record_card_label_anchor`) stays empty, like floor 4's parcels. The puzzle UI owns any card values.

### Routes and clearances

Footprints come from the Layout table, and were checked by script for overlaps and for gaps under 0.4 m. Every gap under 0.4 m is within a group or is a deliberate wall offset.

| Route or check | Result |
| --- | --- |
| Lift out | from the landing east along z 0.42 to 1.70 (1.28 m between the records table's south end and the lift's south jamb line), then the open front floor |
| Open route around the records table | east of the records table: x -4.09 to the reconciliation table's west end (-2.43), 1.66 m wide (the rug's edge at -2.04 is flat). It continues north past the table's end (z -2.02) into the 2.15 m deep space in front of the board (board front z -4.17) |
| Narrowed aisle (the obstacle) | the wall aisle west of the records table, x -6.85 to -5.32 (1.53 m when clear). Beside the turned cart the lane is 0.52 m at the `Left07` pilaster foot (x -6.72, z -1.10 to -0.60), 0.53 to 0.57 m elsewhere, and 0.08 m on the table side. Like floor 5's trolley (about 0.5 m), it narrows rather than blocks. The repository still has no player body, so the lane has to be re-checked against the player capsule once one exists |
| Reconciliation table | standing strip in front (table front z -1.49) to the open floor: unlimited, with the rug under it. Behind the table, 1.49 m to the back planters and 2.34 m to the back wall. 3.37 m from its east end to the filing cabinet |
| Zone 4 | rack front z -4.30 to the table's back z -2.72: 1.58 m. The rack and the cabinet group are 2.2 m apart |
| Groups apart | records table to the reconciliation table 1.66; records table to the board group 2.15; back planters to the board 0.64 and to the rack 0.54; front-left lamp to the lift landing 0.97 |
| Gaps within groups | board to its lamp 0.10; folder 0.09 in front of the easel's front foot; bins 0.43 apart and 0.16 in front of the trays, 0.19 in front of TOTAL; trays 0.67 from TOTAL; cards 0.07 across and 0.05 between rows; tokens 0.06 apart; cabinet to its lamp 0.24; front-left lamp to the planter 0.27 |
| Wall offsets | board 0.08 off the back wall; board lamp 0.14 from the `Left08` and `Back00` pilaster feet; back planter pots 0.12 from the back pilaster feet; rack 0.05 off the back wall; cabinet 0.07 from the `Right05` foot; front planters 0.30 off the side walls at the foliage |
| Free floor | collision footprints cover about 16.1 m² of the 130 m² usable floor (12%), or 27.2 m² (21%) counting the rug. About 79% stays clear, well over the required third, mostly the front band and the right-hand middle |

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four zones, each with one job and one anchor: the records table (arrival and records), the board (running total), the reconciliation table on its rug (focal), and the rack (stock store). The top-down render shows four separate groups with clear floor between them | 4 |
| R2 Focal point | The reconciliation table is on the centre line, right under the floor board. TOTAL sits on the centre line, with mirrored trays, five evenly spaced bins and the rug in front, and planters at both back pilasters frame it. Nothing taller than the table stands between it and the camera. In the mock-up render the eye lands on the table and rug first | 4 |
| R3 Alignment | Everything is square (0°, 90° or -90°). The bins are 0.90 m apart, the trays mirror each other, and the cards sit on a regular grid. Every world position is on the 0.05 m grid except the two tables' ±1.215, which is set by their meeting seam (as on floor 5). The cart's 8° is the obstacle exception | 4 |
| R4 Groupings | The board has a lamp beside it and a folder at its foot. The records table holds every card and token, with the cart parked against it. The reconciliation table carries TOTAL, trays and bins, with the rug and framing planters. The rack holds two boxes. The cabinet has its lamp. Each front corner has a planter, and the left one also has a lamp | 4 |
| R5 Clearance | Every route is at least 0.9 m (the open route is 1.66 m), groups are at least 0.54 m apart, and wall pieces sit 0.05 to 0.14 m off the wall. The only exception is the narrowed aisle beside the cart (0.52 m), which fails R5 on purpose because the challenge guide asks for it | 4 |
| R6 Balance | Tall pieces alternate across the view: board and lamp at back-left against rack at back-right, the cart against the cabinet and lamp in the middle band, and a lamp and planter at front-left against a planter at front-right. The low tables and rug sit between them. The front band is open, as on floors 4 and 5. If the critic finds the front-right light, the fallback is a second lamp at (6.25, 0, 2.95), mirroring `ArrivalCorner` | 4 |
| R7 Restraint | About 79% of the floor is clear. Small decor per zone: zone 1 has a lamp and a planter (2; the records table holds only counted props); zone 2 a lamp and a folder (2); zone 3 the rug and two planters (3); zone 4 two rack folders, the cabinet's lamp and a planter (4). No decor repeats a counted prop: there are no loose cards, trays, bins, numbers or cardboard boxes, and the cart's load is hidden | 4 |
| R8 Palette | Everything uses the kit's warm wood, kraft, cream paper, brass and cloth on the theme's greys. There is one accent, green, used three times (rug, TOTAL digits, sage cabinet), and the lamp shades are overridden so they do not add a fourth. The bin colours are the guide's required "reuse Floor 4 bins" variant and are not part of the accent count. Red, yellow and teal appear nowhere as decor | 4 |
| R9 Storytelling | From the render: "cards come up to the records table by the lift, get counted into the bins and trays on the big table, and the totals are checked on the board and the green display, while a maintenance cart is in the way by the lift". The cart is plausible: it is parked against the records table near the lift, with tools on top (once `toolbox` exists) | 4 (3 without the toolbox) |
| R10 Readability | The board, TOTAL and its caption, the bin letters and captions, the tray labels, the cards and the tokens all face the camera with nothing in front of them (see the sight lines). The floor board, banner, clock and emblem stay in view. The cards are flat, so they read at about 0.87 of their face from this camera, against 0.5 if they stood upright | 4 |

## Missing models

### GLBs without an object scene (build the scene only)

Build each like the existing ones (`Model`, plus `Body/Collision` with one `BoxShape3D` around the mesh bounds for furniture, plus an optional `Text`). Add it to `features/world/scenes/objects/objects.txt` and to the asset guide's "Object scenes" table.

| GLB | Scene | Build notes |
| --- | --- | --- |
| `record_card.glb` (PRP-01, 0.23 × 0.31 × 0.02, cream `paper_warm` with a `cloth_teal` band) | `record_card.tscn` | `Model` plus an empty `Text` `Label3D` at `record_card_label_anchor` (0, 0.125, 0.007), Fredoka, ink, facing +Z in the card's frame (so it lies face-up when the card is laid flat). No collision (small prop on furniture). Floors 11+ also use stock cards |
| `office_cart.glb` (OBS-02, 0.51 × 0.90 × 0.79, two decks and a brass handle) | `office_cart.tscn` | `Model` plus `Body/Collision`, a `BoxShape3D` of 0.51 × 0.90 × 0.79 at (0, 0.445, -0.037). No `Text`. Leave `office_cart_load` visible in the shared scene; floor 7 hides it on its instance, as floor 5 does with the trolley. Floor 8's "delivery cart" can use it with the load shown |

### New model

| Model | Who | Brief |
| --- | --- | --- |
| `toolbox.glb` | `environment-artist` | **Purpose:** turns the plain two-deck cart into a *maintenance* cart (R9), so the obstacle reads as a cart someone left mid-job. It sits on the cart's upper deck. Optional: without it, the bare cart still works as the obstacle. **Size:** built at scale 1, a 0.40 × 0.16 × 0.20 m open-top tote, with a centre handle rising to 0.30 m in total. Built at 0.40 × 0.295 × 0.21 m: the ink outline and the rag add 0.01 m of depth, and it still fits on the cart's upper deck clear of the handle. Origin at the bottom centre. **Materials:** a `wood_warm` tote with `wood_ink_trim` edges and a `brass` dowel handle. A screwdriver with a `rubber_dark` grip and a `brass` spanner stand up inside, plus a folded `paper_warm` rag over one end; `ink_outline`. No red, yellow or teal (those colours carry meaning). **Silhouette:** a long low box with an arched centre handle and a few tool tips poking up, so it reads as tools even from the overview camera; low-poly, office-retro like the other props. Scene `toolbox.tscn`: `Model` only, no collision (it sits inside the cart's box) |

## Decisions and open questions

| Topic | Conflict or gap | Recommendation |
| --- | --- | --- |
| Running-total board versus TOTAL display | The challenge guide names a running-total board, and the asset row asks for a green total display. C1 also says "compare the running total" | Use both. The board (UI-01) shows C1's running total step by step (0, 4, 7), and the green TOTAL counter (UI-02) shows each challenge's result, so the player can compare the two. The board's title is "RUNNING / TOTAL"; the puzzle UI writes its value |
| C3 "boxes" | The asset row says "C3 boxes and extras", but the challenge guide's props are trays, not boxes. Separate bins for `boxes` and `items_per_box` would clash with `base` on the letter B, and would need seven bins | The two delivery trays *are* the two boxes, with three cards in each, so C3 uses the challenge guide's own props and the bins stay at five letters (B, C, U, S, E) with no clash. This means floor 7 places no OBS-01 box at all. If C3 must use real boxes (and to match the row's OBS-01 at face value), add `ReconTable` children `BoxX` and `BoxY`: two `cardboard_box_open.tscn` at scale 1.5, labelled "X" and "Y" (not numbers, which read as values, and not B, C, U, S, E or D), on the rug at world (-0.65, 0, -0.10) and (0.65, 0, -0.10), floor 5's arrangement. Their collision (1.06 × 0.94 each) spans x ±0.12 to ±1.18, z -0.57 to 0.37: 0.24 apart, 0.92 in front of the table (the standing strip), 1.31 from the records table. `interactive_objects` then grows to 24, and the trays serve only C1 |
| Pre-grouped items in C3 | "Count the grouped items" could mean the trays already hold three cards each when C3 starts | The layout starts with everything on the records table, as floors 4 and 5 do. If the challenge should start pre-grouped, its setup moves six cards into the trays at runtime. The layout does not change |
| "Reuse OBS-01 boxes" for the obstacle | The asset row's obstacle column lists boxes as well as the cart, but the challenge guide names only the maintenance cart | The obstacle is the cart alone. A box on the cart was considered and dropped: C3 counts boxes, so box decor would break the counted-prop rule (floor 5 hid its trolley's boxes for the same reason). The `toolbox` tells the maintenance story instead. If the C3 fallback (real boxes X and Y) is chosen, OBS-01 is reused there |
| Which cart | `office_trolley` (platform) is floor 5's obstacle; `office_cart` (two-deck utility cart) exists but has no scene | Use `office_cart`, so floor 7's obstacle is not a copy of floor 5's, and build its scene. Hide its load and add the `toolbox` |
| Narrow, not block | Both guides say "narrows". Floor 4 blocked its aisle; floor 5 narrowed to about 0.5 m | Narrow to 0.52 m, like floor 5. Re-check against the player capsule once a player body exists; if the capsule fits through 0.52 m, slide the cart 0.15 m west (lane 0.37 m) |
| Heater covers | This floor hides `HeaterCovers`, so the clearances above run to the wainscot (x ±6.85) | Keep them hidden. If they are ever shown, the left rear cover's face (x -6.60, z -3.84 to -1.56) cuts the cart lane to about 0.30 m at the cart's back end, and the front lamps and planters still clear the covers' line |
| Card scale | At scale 1.5 ten flat cards (0.35 × 0.47 each) do not fit on the records table with the tokens | Use scale 1 cards (0.23 × 0.31, about A4 size), as floor 5 did for its C4 items. In the mock-up render all ten are clearly visible as cream cards |
| Tray labels | The trays need names that are not numbers (which would read as values) and not bin letters | "D1" and "D2" (delivery 1 and 2), flat on the table in front of each tray, so cards never cover them. Floors 1, 2 and 4 use single letters, but "D" alone would not tell the two trays apart |
| Floor arrows | Floor 5 marked its walkway with arrows. Floor 7's guide does not ask for them | None. The records-table route is wide and visible from the camera. Add floor 5-style arrows round the table's east side only if playtests show players trying the cart lane |
| Warm wood under cloudy light | The theme is a grey work area, but the kit's `wood_warm` tables and rack render as strong orange against grey tiles | Keep the kit wood for consistency with floors 4 and 5 (R8 lists warm wood as a kit material). If the critic scores R8 under 4, give the three work tables and the rack a floor-owned, slightly greyed wood override rather than changing the shared materials |
| Department banner | The shell's banner reads "LOBBY & ADMIN" on floor 7, as on floors 4 and 5 | Not part of this layout. Flag it to the level owner if floors 6-8 should belong to a stock or accounts department |
| Pillars | Floors 4 and 5 added capped piers at the user's request. Floor 7's brief does not ask for them | None. The back pilasters, with a planter in front of each, already frame the focal table. If the user wants piers for continuity, place them at (±3.10, 0, -0.50) beside the rug's back corners: they clear the open route (records table east edge -4.09; pier -3.38) by 0.71 m |
