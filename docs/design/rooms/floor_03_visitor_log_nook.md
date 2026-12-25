# Floor 3: Visitor Log Nook, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_03_visitor_log_nook.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`, board "FLOOR 3 · VISITOR LOG NOOK" / "COPYING VALUES", banner "LOBBY & ADMIN", lobby emblem at (4.92, 3, -5.07)), `lighting_afternoon.tscn` (`LightingAfternoon`, no lamp tint), `PreviewCamera` at (0, 18.99, 9.9) pitched -60° (keep all as is) |
| Theme | `features/world/resources/office/themes/floor_03_visitor_log_nook.tres` (walls sage cream #b1c0a3, tiles olive cream #898c71 / #767961, trim sage #779380) |
| Concept | "Live and copy": one log desk on the centre line holds a matched pair of displays, LIVE and COPY, side by side; guests fill in sign-in cards at a table by the lift; a spill beside the desk forces the dry way round |
| Status | Revision 3, built: revision 1 plus two planters and a clearer desk top (see "Revision 3" at the end). The rest of revision 2 stays proposed, and the tables below still describe it. Revision 1 scored 4.2 (R1 5, R2 4, R3 4, R4 4, R5 5, R6 4, R7 4, R8 4, R9 4, R10 4); the critic and the user found the room on the sparse side, so revision 2 adds planters and a coat stand and folds in the critic's polish (see "Revision 2" at the end). Revision 0 was approved and built with the designer's recommendations (fixed "LIVE" and "COPY" captions, three blank uncounted sign-in cards, no floor arrows, cream-seated chairs, a real low blocking collision on the spill, the overview camera); revision 1 answered the room-critic's 3.8 (R5, R6) |
| Test path | `features/world/tests/unit/objects/test_floor_03_props.gd` (to be written; see "Props test") |

## Story

**A quiet sage-green visitor nook off the lift where the day's log is kept: guests sit at the sign-in table to fill in their cards, the clerk's log desk under the floor board shows the live visitor count beside its copied intake snapshot, the filled cards go into the sage cabinets in the back corner, two chairs wait by the tall window, and a fresh spill beside the desk, marked with a yellow wet-floor sign, sends everyone round the dry strip in front.**

Accent: **sage green**, the theme's trim family (`cloth_sage` / `paint_sage_accent` #789278, `paint_sage` #8a9a78), on the sign-in rug, the two floor-lamp shades and the two filing cabinets. Cream (`paper_warm` #f4ecd8 and a floor-owned `cloth_cream_linen` #e6dbc0 on the seats) is the base. Yellow appears only on the wet-floor sign (attention), teal only on the sign-in cards' header band (information).

### How the room works with the challenges

Every challenge has the same shape: set a live value, copy it into a second variable, change the live value, then compare. The room gives that shape one physical home: the two counters on the log desk, left LIVE and right COPY, the same `numeric_counter` style (the guide's "Godot label variant"). This is interior layout only; the puzzle code that changes the displays is not part of this spec.

| Step | Guide wording | Where in the room | World position | Start state |
| --- | --- | --- | --- | --- |
| arrival | (lift) | the lift opening on the left wall, landing kept clear | x -6.6 to -5.45, z 0.1 to 1.7 | clear |
| sign-in | "Sign-in cards" (prop) | `SignIn/SignInCard1`-`3` lying on the sign-in table by the lift, where guests sign in | table (-4.5, 0.45, -1.25) | three blank cards, face up |
| obstacle | "A spill blocks the direct path. Use the dry strip around the desk." | `Spill/FloorSpill` beside the desk's left end with `Spill/WetFloorSign` standing in its front edge. It covers every straight line from the lift landing and the sign-in table to the LIVE counter. The spill is only 0.24 m from the desk end, so there is **no** walkable strip between them: the dry strip is the open floor round the **front** of the spill (z 0.45 and forward) and on to the desk front | spill x -2.20 to -1.29, z -1.25 to 0.39; sign (-1.75, 0, 0.2) | always there |
| C1 `signed = 4`, `copy = signed`, `signed = 6` | "Set the live count to four. Copy it to the intake counter. Update the live count to six. Run and compare both counters." | `LogDesk/LiveCounter` (caption LIVE), then `LogDesk/IntakeCounter` (caption COPY) | (-0.6, 1.32, -0.875) and (0.6, 1.32, -0.875) | both show "0" |
| C2 `stock = 3`, `saved = stock`, `stock = 5` | "Record the original stock, copy it to the saved counter, then update stock." | same pair: LIVE holds `stock`, COPY holds `saved` | same | both "0" |
| C3 `queue = 2`, `snapshot = queue`, `queue = 1` | "Set the queue, take its snapshot, then change the queue." | same pair: LIVE holds `queue`, COPY holds `snapshot` | same | both "0" |
| C4 `visitors = 7`, `intake = visitors`, `visitors = 9` | "Act out all three lines. Run and compare the counters. Explain why the intake value stayed at seven." | same pair: LIVE holds `visitors`, COPY holds `intake` | same | both "0" |

The player stands at the desk front on the dry strip (about (0, 0, -0.25)) and sees both displays at once. The preview camera is fixed and both displays face it (+Z), so after every Run the pair reads side by side.

## Sources

| Source | What it requires |
| --- | --- |
| `floor-asset-guide.md`, floor 3 row (line 48) | theme "muted green and cream"; ENV-01 (shell), FUR-01 (desk), PRP-01 (sign-in cards), UI-02 (counters). **Godot label variant:** live and snapshot counters use the same display style. Use the shared PRP-01 sign-in cards. C1 signed and copied values; C2 stock and saved; C3 queue and snapshot; C4 visitor and intake. OBS-03 spill beside the desk |
| `floor-asset-guide.md`, shared assets | OBS-03 "Spill decal or simple spill mesh", reused on floors 3, 10, 17, 20, 28; PRP-01 "Cards, tokens, folders..."; UI-02 "Numeric counter or display housing" |
| `floor-challenge-guide.md`, Floor 3 | Objective: save an intake snapshot while the live visitor count changes. Concept: assigning a value from another variable. Props: sign-in cards, live counter, intake counter. Obstacle: a spill blocks the direct path; use the dry strip around the desk |
| `floor-challenge-guide.md`, C1-C4 | four Act/Explain steps, each "set live, copy, change live, compare both counters" (table above) |
| `interior-style-guide.md` | R1-R10, decor kit, scoring (4 or more on every rule) |

Counts the challenge needs: **exactly two** `numeric_counter`s (LIVE and COPY), **one** spill, **one** desk. The sign-in cards are not counted by any step (see Decisions); there are exactly three and nothing else in the room looks like a card.

What the guides need that the room lacks: no object scenes yet for the existing `record_card.glb`, `floor_spill.glb`, `filing_cabinet.glb` and `file_folder.glb`, and no wet-floor sign (see Missing models). The arched shell has no planters, so nothing frames zones for free.

## Room measurements

From `tools/world/measure_room.gd -- 3` and `measure_objects.gd`. Metres; +Y up, -Z the back wall, +Z toward the camera.

| Item | Value |
| --- | --- |
| Floor | slab x -7.15 to 7.15, z -5.25 to 4.45; tile top about y 0.01 (measured to two decimals) |
| Usable floor | x -6.6 to 6.6 (inside the heater cabinets), z -5.0 (the back wainscot face is at z -5.05; the back pilaster feet stand out to z -4.92 only at x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35 and 6.50 to 7.00) to 4.45 (open front edge) |
| Back wall | face z -5.07, solid to y 4.20; pilaster feet x -7.00 to -6.50, -3.35 to -2.85, 2.85 to 3.35, 6.50 to 7.00, out to z -4.92; double sconces on the inner pilasters at y 2.60 to 3.07, out to z -4.45; two high arched windows x -5.87 to -3.97 and 3.97 to 5.87, sills at y 4.29 (above everything) |
| Left wall | face x -6.88; segments z 3.50 to 4.25, 1.70 to 2.42, -1.50 to 0.10, -5.20 to -3.90. Gaps: **0.10 to 1.70 is the lift** (door leaf, glass, car floor, call plate at z 1.95 to 2.15), 2.42 to 3.50 and -3.90 to -1.50 are windows. Heater cabinets x -6.85 to -6.60 at z 2.48 to 3.44 and -3.84 to -1.56; pilaster feet z -1.10 to -0.60 and -4.75 to -4.25 (to x -6.72) |
| Right wall | face x 6.88; segments z 3.45 to 4.25, 1.20 to 2.25, -2.65 to -1.60, -5.20 to -3.85. Gaps are three tall arched windows (reveals from y 1.14): z 2.25 to 3.45, -1.60 to 1.20, -3.85 to -2.65. Heater cabinets x 6.60 to 6.85 at z 2.31 to 3.39, -1.54 to 1.14, -3.79 to -2.71; pilaster feet z 1.48 to 1.98, -2.38 to -1.88, -4.75 to -4.25 |
| Doors | none. The lift is the only entrance |
| Back-wall decor | floor board x -2.21 to 2.21, y 1.44 (ledge) to 4.32; company plaque "BYTEWORKS INC." x -1.88 to 1.88, y 4.69 to 5.31; banner "LOBBY & ADMIN" x -6.2 to -3.8, y 2.30 to 2.80; clock x -5.36 to -4.64, y 2.94 to 3.66; lobby emblem x 4.20 to 5.64, y 2.28 to 3.72 |
| Planters | none in the arched shell |
| Camera | `PreviewCamera` (0, 18.99, 9.9), pitched -60°, about 21 m from the desk front (revision 1); it sees the whole floor, the back wall up to the plaque, and the side walls in steep perspective. The bottom edge of the view is the floor's open front edge (z 4.45) |
| Sun | the afternoon sun throws the right windows' arched light patches across the right and centre floor (x 0 to 5, z -2.5 to 4.4); nothing in the plan stands in them except the dry strip |
| Editor transform overrides | none. `ChapterEmblem` at (4.92, 3, -5.07) is the only transform in the floor scene |

Model sizes (native; every group is placed at scale 1.5):

| Model | Native bounds (w × h × d) | Notes |
| --- | --- | --- |
| `office_desk` | 1.458 × 0.901 × 0.743 (z -0.334 to 0.409) | counter anchor (0, 0.882, 0.25), top anchor (0, 0.62, -0.05); collision 1.46 × 0.9 × 0.74 at (0, 0.44, 0.04); front (+Z) is the tall ledge |
| `numeric_counter` | 0.576 × 0.376 × 0.216 | screen on +Z; label anchor (0, 0.21, 0.065); top y 0.368; no collision |
| `office_chair` | 0.573 × 0.804 × 0.522 | back on -Z, faces +Z; collision 0.57 × 0.8 × 0.52 at (0, 0.4, -0.02) |
| `visitor_chair` | 0.478 × 0.788 × 0.501 | back on -Z, faces +Z; collision 0.48 × 0.79 × 0.5 at (0, 0.39, -0.02) |
| `low_table` | 0.918 × 0.318 × 0.518 | top anchor y 0.30; collision 0.92 × 0.32 × 0.52 |
| `side_table` | 0.416 round × 0.416 | top anchor y 0.40, sage top; collision 0.42 cube |
| `floor_lamp` | 0.376 × 1.414 × 0.376 | sage shade; collision 0.38 × 1.41 × 0.38 |
| `rug` | 2.716 × 0.025 × 1.816 | sage field, cream border; no collision |
| `cardboard_box` | 0.478 × 0.358 × 0.379 | collision 0.48 × 0.36 × 0.38 |
| `paper_stack` | 0.231 × 0.053 × 0.191 | no collision |
| `record_card` (PRP-01) | 0.230 × 0.310 × 0.022, upright | cream card, teal header band, ink edge; label anchor (0, 0.125, 0.007), title anchor (0, 0.255, 0.010); no scene yet |
| `floor_spill` (OBS-03) | 1.089 × 0.007 × 0.605 (x -0.524 to 0.565, y 0.001 to 0.008) | `spill_liquid` #8db3ae, `spill_edge` #6a938f; no scene yet |
| `filing_cabinet` | 0.498 × 1.118 × 0.569 (z -0.269 to 0.300) | three drawers on +Z with brass pulls and label plates; `paint_sage`; no scene yet |
| `file_folder` | 0.352 × 0.267 × 0.045, upright | kraft; no scene yet |

## Top-down plan

One character is 0.25 m. x runs from -7.15 (left) to 7.15 (right), and each row's z is printed on the right. Back wall at the top, camera side at the bottom. `:` outlines the four zones (outlines snap to the 0.25 m grid, so neighbouring outlines can touch; the real gaps are in "Routes and clearances").

```
====bbbbbbbbbb======BBBBBBBBBBBBBBBBB========mmmmmm======   z -5.12
| ::::::::::::::PPP:::::::::::::::::::PPP xxxFFFFFF:::: |   z -4.88
| PPP          :PPP                   PPP xxxFFFFFF PPP |   z -4.62
| PPP          :PPP                   PPP xxxFFFFFF PPP |   z -4.38
| :            ::                       : :  FFFFFF   : |   z -4.12
w :            ::                       : ::::::::::::: w   z -3.88
wh:            ::                       :              hw   z -3.62
wh:            ::                       :              hw   z -3.38
wh:~~~~~~~~~~~~~:                       :              hw   z -3.12
wh:~LL~vvv~vvv~~:          ooo          :              hw   z -2.88
wh:~LL~vvv~vvv~~:          ooo          :               w   z -2.62
wh:~~~~vvv~vvv~~:          ooo          :               |   z -2.38
wh:~~~~vvv~vvv~~:          ooo          :               |   z -2.12
wh:~~~~~~~~~~~~~:                       :               |   z -1.88
wh:~~~~~TTTTT~~~:       DDDDDDDDD       :               w   z -1.62
| :~~~~~ccccc~~~:       DDDDDDDDD       :              hw   z -1.38
| :~~~~~ccccc~~~:   %%%%DDDDDDDDD       :              hw   z -1.12
| :~~~~~TTTTT~~~:   %%%%IIIIDCCCC       :              hw   z -0.88
| :~~~~~~~~~~~~~:   %%%%DDDDDDDDD       :              hw   z -0.62
| PP           ::   %%%%                :              hw   z -0.38
| PP           ::   %%%%                :              hw   z -0.12
E >>>>>        ::   %!!%                :              hw   z  0.12
E >>>>>        ::   %!!%                :      ::::::::hw   z  0.38
E >>>>>        ::::::::::::::::::::::::::      :  LL  :hw   z  0.62
E >>>>>        :                               :  LL  :hw   z  0.88
E >>>>>        :                               :~~~~~~:hw   z  1.12
E >>>>>        :                               :~~vvv~: |   z  1.38
E >>>>>        :                               :~~vvv~: |   z  1.62
| :            :                               :~~vvv~: |   z  1.88
| :KK          :                               :~~tt~~: |   z  2.12
| :KK          :                               :~~tt~~:hw   z  2.38
wh:            :                               :~~tt~~:hw   z  2.62
wh:            :                               :~~vvv~:hw   z  2.88
wh:            :                               :~~vvv~:hw   z  3.12
wh:            :                               :~~vvv~:hw   z  3.38
| PPP          :                               :~~~~~~: |   z  3.62
| PPP          :                               :      : |   z  3.88
| PPP:::::::::::                               ::::::P: |   z  4.12
|                                                       |   z  4.38
```

| Mark | Meaning |
| --- | --- |
| `=` `\|` | back wall, side walls |
| `B` `b` `m` | floor board, banner and clock, lobby emblem (on the back wall) |
| `E` `>` | lift opening; the landing kept clear in front of it |
| `w` `h` | window in a side wall; wall-hung heater cabinet under it |
| `~` | sign-in rug and waiting rug (sage) |
| `T` `c` | sign-in table; the three sign-in cards on it |
| `v` | visitor chair (cream seat) |
| `L` | floor lamp (sage shade) |
| `D` `I` `C` | log desk; LIVE counter; COPY counter (on the desk's front ledge) |
| `o` | clerk's office chair |
| `%` `!` | the spill (OBS-03); the wet-floor sign standing in it |
| `F` `x` | two filing cabinets; cardboard box |
| `t` | side table |
| `P` | planter (revision 2): bushes in the back corners, snake plants at the board and beside the lift, a slim snake in the front-right corner, a palm in the front-left corner |
| `K` | coat stand (revision 2) |

The dry strip is the open floor round the front of the spill: from the lift landing along z 0.5 to 1.5, past the wet-floor sign's front (z 0.43), then up to the desk front. The spill sits 0.24 m from the desk end (collision boxes x -1.34 and -1.10), too narrow to walk, so nobody passes between them. Every straight line from the lift landing (x -6.6 to -5.45, z 0.1 to 1.7) to the LIVE counter's front (x -1.0 to -0.2, z -0.25) crosses the spill's collision (x -2.16 to -1.34, z -1.18 to 0.32) or the sign's (x -1.98 to -1.53, z -0.03 to 0.43): from the landing centre (-6.2, 0.9) to (-0.6, -0.25) the line is at z 0.07 at x -2.16 and z -0.10 at x -1.34; from the landing's far corner (-5.45, 1.7) it is at z 0.31 at x -1.98, inside the sign. The dry way is about 0.3 m longer than the direct one, so it is a visible detour, not a chore.

## Zones

| Zone | Job | Anchor | Contents | Extent |
| --- | --- | --- | --- | --- |
| 1 Arrival and sign-in | where guests step off the lift, hang their coats and fill in their sign-in cards (the "Sign-in cards" prop) | the sage rug under the sign-in table | rug, low table with three sign-in cards, two visitor chairs side by side behind the table facing it (and the camera), floor lamp at the rug's back-left corner; along the left wall a bush in the back-left corner, a slim snake plant and a coat stand either side of the lift, and a palm in the front-left corner (revision 2) | x -6.6 to -3.20, z -4.85 to 4.33 (the lift landing and the open front-left floor stay clear inside it) |
| 2 Log desk | the focal point: the matched LIVE and COPY displays every challenge uses, and the spill beside it | the log desk on the centre line under the floor board | desk, LIVE and COPY counters on the ledge, clerk's chair behind, paper stack and file folder on the top; the spill and wet-floor sign at its left end; a matching pair of snake plants at x ±2.75 against the back wall, framing the board and the desk axis (revision 2) | x -3.01 to 3.01, z -4.86 to 0.43 |
| 3 Records | where copied cards are filed; the story's "snapshot kept" | the pair of sage filing cabinets against the back wall | two filing cabinets, a file folder and a paper stack on top, a cardboard box beside, a bush in the back-right corner (revision 2) | x 3.42 to 6.49, z -4.99 to -4.10 |
| 4 Window waiting | where signed-in guests wait to be logged | a small sage rug under the pair, by the tall front-right window | rug, two visitor chairs facing the room, side table between them with a paper stack, floor lamp at the rug's back end, a slim snake plant in the front-right corner (revision 2) | x 4.78 to 6.43, z 0.47 to 4.28 |

## Layout

Every group is scaled 1.5 (`Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, x, y, z)`). Group positions are world positions. Child positions and turns are local to the group (multiply positions by 1.5 for world offsets). Turns are about +Y, counter-clockwise seen from above: 90° turns a piece's +Z front toward +X, -90° toward -X. All child positions are on a 0.05 m grid except anchor heights and the cabinet pair (±0.26, to leave a 0.03 m gap between their collision boxes).

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Position (local) | World centre and footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `LogDesk` (0, 0, -1.25) | `Desk` | `office_desk.tscn` | FUR-01 | the log desk, focal point on the centre line | (0, 0, 0) | (0, 0, -1.25); x -1.09 to 1.09, z -1.75 to -0.64 | 0° | ledge on +Z | yes |
| | `ClerkChair` | `office_chair.tscn`, seat recoloured (see Finishes) | decor | the clerk's seat; says someone keeps this log | (0, 0, -0.8) | (0, 0, -2.45); x -0.43 to 0.43, z -2.87 to -2.09 | 0° | +Z (toward the desk) | yes |
| | `LiveCounter` | `numeric_counter.tscn` | UI-02 | the live value (`signed`, `stock`, `queue`, `visitors`) | (-0.4, 0.882, 0.25) on the counter anchor line | (-0.6, 1.323, -0.875); x -1.03 to -0.17 | 0° | +Z | no |
| | `LiveCounter/Caption` | `Label3D` | - | "LIVE", flat just above the housing | (0, 0.40, -0.02), -90° about X (revision 1: was (0, 0.39, 0)) | (-0.6, 1.923, -0.905) | - | up | no |
| | `IntakeCounter` | `numeric_counter.tscn` | UI-02 | the copied snapshot (`copy`, `saved`, `snapshot`, `intake`) | (0.4, 0.882, 0.25) | (0.6, 1.323, -0.875); x 0.17 to 1.03 | 0° | +Z | no |
| | `IntakeCounter/Caption` | `Label3D` | - | "COPY", flat just above the housing | (0, 0.40, -0.02), -90° about X (revision 1: was (0, 0.39, 0)) | (0.6, 1.923, -0.905) | - | up | no |
| | `PaperStack` | `paper_stack.tscn` | decor | today's log sheets, between the two counters | (0, 0.623, -0.2) on the top (revision 3: was (-0.45, 0.623, -0.15)) | (0, 0.935, -1.55) | 0° | up | no |
| | `FileFolder` | `file_folder.tscn` | decor | the intake file, standing at the back right of the top | (0.45, 0.62, -0.3) (revision 2: was z -0.2, so it no longer shows behind the COPY caption) | (0.675, 0.93, -1.70) | 0° | +Z | no |
| `Spill` (-1.75, 0, -0.4) | `FloorSpill` | `floor_spill.tscn` (new scene) | OBS-03 | the obstacle: a puddle beside the desk's left end, across the direct path | (0, 0.0047, 0) | (-1.75, 0.007, -0.4); x -2.20 to -1.29, z -1.25 to 0.39; collision x -2.16 to -1.34, z -1.18 to 0.32; bottom y 0.0085, top 0.019, above the tiles | 90° (long side along z) | up | yes (blocks walking; see Missing) |
| | `WetFloorSign` | `wet_floor_sign.tscn` (new model) | decor (part of the obstacle) | explains the spill and marks it from the lift side | (0, 0, 0.4) | (-1.75, 0, 0.2); x -1.98 to -1.53, z -0.03 to 0.43 | 0° | +Z | yes |
| `SignIn` (-4.5, 0, -1.25) | `Rug` | `rug.tscn`, child scale (0.761, 0.9, 1.028) (revision 2: was (0.9, 0.9, 1.0)) | decor | zone 1 anchor; accent 1 | (-0.1667, 0, -0.4) (revision 2: was (0, 0, -0.35)) | (-4.75, 0, -1.85); x -6.30 to -3.20, z -3.25 to -0.45 | 0° | - | no |
| | `SignInTable` | `low_table.tscn` | decor | where the cards are filled in | (0, 0, 0) | (-4.5, 0, -1.25); x -5.19 to -3.81, z -1.64 to -0.86; top y 0.45 | 0° | - | yes |
| | `SignInCard1`-`3` | `record_card.tscn` (new scene from the existing GLB) | PRP-01 | the sign-in cards, blank, lying face up with the teal band toward -Z so they read upright | (-0.3, 0.311, 0.15), (0, 0.311, 0.15), (0.3, 0.311, 0.15); rotation (-90°, 0, 0) | origins (-4.95, 0.467, -1.025), (-4.5, ...), (-4.05, ...); each card centred at z -1.25, 0.35 × 0.47 m, 0.11 m apart | 0° | up | no |
| | `ChairLeft` | `visitor_chair.tscn`, seat recoloured | decor | a guest's seat behind the table, in line with card 1 | (-0.3, 0, -0.8) | (-4.95, 0, -2.45); x -5.31 to -4.59, z -2.86 to -2.11 | 0° | +Z (toward the table and the camera) | yes |
| | `ChairRight` | `visitor_chair.tscn`, seat recoloured | decor | a guest's seat behind the table, in line with card 3 | (0.3, 0, -0.8) | (-4.05, 0, -2.45); x -4.41 to -3.69, z -2.86 to -2.11 | 0° | +Z | yes |
| | `FloorLamp` | `floor_lamp.tscn` | decor | in the rug's back-left corner, tall piece on the left; accent 2 | (-0.9, 0, -1.0) | (-5.85, 0, -2.75); x -6.14 to -5.57, z -3.04 to -2.47 | 0° | - | yes |
| `Records` (4.9, 0, -4.55) | `CabinetLeft`, `CabinetRight` | `filing_cabinet.tscn` (new scene) | decor | where the copied cards are filed; tall piece on the right; accent 3 | (-0.26, 0, 0), (0.26, 0, 0) | (4.51, 0, -4.55), (5.29, 0, -4.55); together x 4.14 to 5.67, z -4.96 to -4.10 | 0° | drawers on +Z | yes |
| | `CabinetFolder` | `file_folder.tscn` | decor | a folder standing on the left cabinet | (-0.26, 1.109, 0) | (4.51, 1.664, -4.55) | 0° | +Z | no |
| | `CabinetPapers` | `paper_stack.tscn` | decor | papers on the right cabinet | (0.26, 1.112, 0) | (5.29, 1.668, -4.55) | 0° | up | no |
| | `Box` | `cardboard_box.tscn` | decor | old cards boxed for the archive; back in line with the cabinets | (-0.8, 0, -0.05) | (3.7, 0, -4.625); x 3.42 to 3.99, z -4.99 to -4.27 | 90° | - | yes |
| `Waiting` (5.6, 0, 2.4) | `Rug` | `rug.tscn`, child scale (0.692, 0.6, 0.6) (revision 2: was 0.6) | decor | zone 4 anchor; the same sage as the sign-in rug | (0, 0, 0) | (5.6, 0, 2.4); x 4.78 to 6.42, z 0.99 to 3.81 | 90° (long side along z) | - | no |
| | `ChairBack`, `ChairFront` | `visitor_chair.tscn`, seat recoloured | decor | two guests' seats under the tall window, facing the room and the desk | (0, 0, -0.5), (0, 0, 0.5) | (5.6, 0, 1.65), (5.6, 0, 3.15); x 5.26 to 6.01; z 1.29 to 2.01 and 2.79 to 3.51 | -90° | -X | yes |
| | `SideTable` | `side_table.tscn` | decor | between the chairs | (0, 0, 0) | (5.6, 0, 2.4); x 5.29 to 5.92, z 2.09 to 2.72 | 0° | - | yes |
| | `Magazines` | `paper_stack.tscn` | decor | reading for the wait | (0, 0.403, 0) on the top | (5.6, 0.605, 2.4) | 0° | up | no |
| | `FloorLamp` | `floor_lamp.tscn` | decor | closes the row at the back end, its base on the rug's back edge; tall piece balancing the left lamp | (0, 0, -1.1) | (5.6, 0, 0.75); x 5.32 to 5.89, z 0.47 to 1.04 | 0° | - | yes |
| `Planters` (0, 0, 0), scale 1 (revision 2, new) | `CornerBushLeft` | `planter_bush.tscn` (missing: split from the lounge planters, see Missing models) | decor | fills the back-left corner behind the sign-in lamp | (-6.25, 0, -4.55) | pot x -6.54 to -5.96, z -4.85 to -4.25; leaves about 0.83 × 0.99 m, 1.49 m tall | 0° | - | yes (pot) |
| | `BoardSnakeLeft`, `BoardSnakeRight` | `planter_snake.tscn` (missing) | decor | a matching pair against the back wall framing the floor board and the desk axis (R2) | (-2.75, 0, -4.6), (2.75, 0, -4.6) | pots x -3.01 to -2.49 and 2.49 to 3.01, z -4.86 to -4.35; 1.19 m tall, under the board's bottom (1.75) in the camera view | 0° | - | yes (pot) |
| | `CornerBushRight` | `planter_bush.tscn` | decor | fills the back-right corner beside the cabinets | (6.2, 0, -4.5) | pot x 5.91 to 6.49, z -4.80 to -4.20; 0.24 m from the right cabinet | 0° | - | yes (pot) |
| | `LiftSnake` | `planter_snake_slim.tscn` (missing) | decor | frames the lift's back side, between the lift and the sign-in rug | (-6.4, 0, -0.2) | pot x -6.58 to -6.22, z -0.38 to -0.02; 1.13 m tall; 0.12 m behind the landing | 0° | - | yes (pot) |
| | `WindowSnake` | `planter_snake_slim.tscn` | decor | the plant beside the waiting pair, in the front-right corner | (6.25, 0, 4.1) | pot x 6.07 to 6.43, z 3.92 to 4.28 | 0° | - | yes (pot) |
| | `CornerPalm` | `planter_palm.tscn` (missing) | decor | fills the front-left corner; its fronds overhang the open front-left floor above head height | (-6.2, 0, 3.95) | pot x -6.57 to -5.83, z 3.57 to 4.33; 2.6 m tall | 0° | - | yes (pot) |
| | `CoatStand` | `coat_stand.tscn` (missing: new model) | decor | where arriving visitors hang their coats, at the lift's front side | (-6.25, 0, 2.15) | x -6.475 to -6.025, z 1.925 to 2.375; 0.23 m in front of the landing | 0° | hooks face +Z | yes |

### Counts

- **Displays:** exactly 2 `numeric_counter`s, LIVE on the left and COPY on the right, both showing "0" at the start. No other display, board or screen is added.
- **Sign-in cards:** exactly 3 `record_card`s, all on the sign-in table. No other card, badge, token or ticket in the room; the paper stacks are plain white sheets and the folders are kraft, so neither reads as a card.
- **Spill:** exactly 1 `floor_spill`, with 1 wet-floor sign.
- **Desk:** exactly 1 `office_desk`, so "the desk" in the obstacle is unambiguous.
- Chairs are decor and nothing on this floor counts them (4 visitor chairs, 1 office chair). Two rugs, both decor. Seven planters and one coat stand (revision 2), all decor; none carries a label or a number.

### Captions

Same style as floor 2's: Fredoka, ink #5a3217, `font_size` 64, `pixel_size` 0.003, ink outline (`outline_size` 14, `outline_modulate` #5a3217), lying flat, -90° about X, `double_sided` off. Revision 1 moves each caption to counter-local (0, 0.40, -0.02), 0.032 above the housing's top and 0.02 toward its back, so the letter bottoms clear the housing's front frame in the camera view (the critic saw them touching at (0, 0.39, 0)); in the revision mock-up the whole of LIVE and COPY shows above the frame at the overview and at 6.5 m. A 4-letter word is about 0.46 m native wide, inside the housing's 0.576 m top, and the letters stay inside its 0.216 m depth. The ink outline is kept rather than a cream one, to match floor 2. The two captions are the only difference between the two displays: the guide asks for the same display style.

### Routes and clearances

| Route or gap | Width |
| --- | --- |
| Lift landing (x -6.6 to -5.45, z 0.1 to 1.7) | clear; the lift snake's pot stands 0.12 m behind it and the coat stand 0.23 m in front of it, both against the left wall, so the player steps out between them toward +X; the sign-in rug's front edge (z -0.45) is 0.55 m behind it; the open front-left floor (x -5.8 to -3.2, z 1.7 to 3.5) stays clear as the lift approach |
| Dry strip: lift landing round the front of the spill to the desk front | 2.0 m or more wide: from the sign's front (z 0.43) to the waiting lamp (z 0.47) the strip runs the room's width, and in front of that it is open to the room's front edge (z 4.45); at the desk front it is 3.7 m wide between the spill (x -1.29) and the waiting rug (x 4.78) |
| Sign-in rug to spill (the wet, direct way) | 1.0 m (rug edge -3.20 to spill -2.20; revision 2, was 0.47); the floor is open but the spill's collision still closes the direct line |
| Spill to desk end | 0.24 m between collision boxes (x -1.34 to -1.10); the spill sits "beside the desk" on purpose; **not** a walkway, the dry way goes round the spill's front |
| Desk back to clerk chair | 0.34 m (the chair pulled up to the kneehole); chair to the back wainscot 2.18 m |
| Sign-in table to its chairs | 0.47 m leg room (table back -1.64 to chair fronts -2.11); 0.18 m between the two chairs |
| Sign-in lamp to the left chair, to the rug edges | 0.26 m; 0.16 m in from the left edge and 0.21 m from the back edge |
| Planters and coat stand to anything | every pot stands against a wall or in a corner; nearest gaps: board snakes to the records box 0.41 m and to the clerk chair 2.06 m, back-right bush to the cabinets 0.24 m (one wall line), back-left bush to the sign-in lamp 1.21 m, coat stand to the palm 1.2 m. None is in the dry strip (z 0.43 to 2.43 in front of the spill) or on the spill |
| Records box to cabinets | 0.15 m; cabinet backs to the wainscot 0.09 m, box back 0.06 m |
| Desk to records | 2.3 m (x 1.09 to 3.42); clerk chair to records 2.99 m |
| Waiting chairs to side table, to lamp | 0.08 m (one row); lamp to the back chair 0.25 m; chair backs to the heater cabinets 0.59 m |
| Records to waiting lamp | 5.4 m; waiting rug to desk 3.7 m |

No collision box overlaps another, a wall, a heater cabinet, a pilaster foot or the lift landing (checked from the bounds above with turns applied).

Clear floor: the usable floor is 13.2 × 9.45 = 125 m²; the zones' footprints (both rugs counted whole), the spill, the seven planters' leaves and the coat stand cover about 24 m², so about 81 % stays clear (revision 2; was 83 %).

## Finishes

The material variant is set on the floor's own instances (Editable Children on the chair instances and their `Model`, surface material overrides on the GLB meshes), never in the shared scenes, as on floor 2.

| Piece | Shared material | Floor-owned override | Why |
| --- | --- | --- | --- |
| `SignIn/ChairLeft`, `ChairRight`, `Waiting/ChairBack`, `ChairFront` | `cloth_terracotta` #b5623f | `cloth_cream_linen` #e6dbc0 (roughness 0.9) | terracotta is outside "muted green and cream" and four orange seats would pull the eye from the desk |
| `LogDesk/ClerkChair` | `cloth_teal` #5f8c86 | `cloth_cream_linen` | teal means information; on the focal piece it would compete with the displays |

Everything else keeps its own materials: warm wood desk, tables and counters; sage rug, lamp shades, side-table top and cabinets; kraft box and folders; cream paper. Checked in the mock-up: cream seats read clearly against the olive tiles and the sage rug, held by their wood frames.

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones with one job each (arrival and sign-in, log desk, records, waiting), each anchored by a rug, the desk or the cabinet pair; revision 2 dresses each zone's walls with its own plants, so the zones read as furnished corners with clear floor between them | 5 |
| R2 Focal point | the log desk sits on the centre line directly under the floor board, its two displays symmetric about x 0; revision 2 frames the board and desk axis with a matching pair of snake plants at x ±2.75 against the back wall; nothing stands between the desk and the camera (the floor in front is the dry strip) | 5 |
| R3 Alignment | every piece square to the walls, turns of 0° or ±90°, on the 0.05 m grid (the sign-in rug's local position is -0.1667 so that its world centre lands on (-4.75, -1.85)); the sign-in chairs each on the centre line of card 1 or card 3; the waiting chairs, table and lamp share x 5.6; the planters sit symmetric about x 0 at the back and in matching corners; the spill is the only organic shape | 4 |
| R4 Grouping | each puzzle prop sits in a group that explains it: the cards on a table with two chairs behind it and a lamp in the rug's corner, the counters on the clerk's desk with chair, papers and folder, the spill with its sign | 4 |
| R5 Walkways | lift landing clear, with the lift snake and the coat stand against the wall either side of it; the dry strip round the spill's front is 2 m or more wide and holds nothing; the sign-in rug now stands 1.0 m from the spill; groups 0.4 m or more apart; sign-in leg room 0.47 m; the only gaps under 0.9 m are inside groups or between a pot and its wall, and the 0.24 m spill-to-desk gap, closed on purpose | 5 |
| R6 Balance | tall pieces in all four quarters: back-left bush and lamp, back-right bush and cabinets, front-left palm and coat stand, front-right lamp and window snake, with the snake pair and the desk on the centre line; the front-left floor is open but framed by the palm and the coat stand, so it reads as the lift approach rather than bare tile | 5 |
| R7 Restraint | 1-4 small decor items per zone (sign-in: lamp, coat stand; desk: paper stack, folder; records: folder, papers, box; waiting: magazines, lamp); the seven planters stand against walls and corners, never on the open floor; about 81 % of the floor clear; no decor repeats the cards or the displays, and no plant carries a label | 4 |
| R8 Palette | sage accent in three kinds of piece (the two rugs, the two lamp shades, the filing cabinets), unchanged in revision 2: the planters bring leaf green in their own foliage colours and white, terracotta and dark pots, and the coat stand is warm wood, so no sage piece is added; yellow only on the wet-floor sign (attention), teal only on the card bands (information) | 4 |
| R9 Storytelling | a visitor log you can read at a glance: step off the lift past the coat stand, sign in at the table, get logged at the desk, cards filed in the cabinets, wait by the window plant. The spill sits on the busiest line, between the sign-in table and the desk, with a wet-floor sign in it | 5 |
| R10 Readability | both displays and both captions face the camera, raised above the housing (revision 1: higher and set back, clear of the front frame); the cards lie face up with nothing in front, and the sign-in chairs stand behind the table, farther from the camera, so they cannot hide the cards; the spill and sign are in the open; board, banner, clock and emblem stay clear (the cabinets top out at y 1.66, under the emblem's 2.28; the lamps stand 2 m or more in front of the wall); revision 2: every planter stands against a wall, behind or beside the props it is nearest to, never between a prop and the camera; the 1.19 m board snakes end below the board (they project onto the wall below y 0.7), and the folder on the desk moved back out of the COPY caption | 4 |

Mock-up renders (scratch only, not in the repository): revision 2 was mocked on the built revision-1 scene in memory: the polish transforms were applied, each planter was the lounge planters GLB with every other plant hidden, and the coat stand was a placeholder (pole, base and a terracotta coat). `floor03/rev3_cam.png` and `floor03/rev3_top.png` in the scratch folder: LIVE and COPY and both "0" readouts are clear, the folder no longer shows behind COPY, the three cards are unhidden, the snake pair stands under the board's bottom edge, the banner, clock, board and emblem are unblocked, the corner bushes fill the back corners, and the palm fills the front-left corner without reaching the coat stand or the landing.

## Missing models

### New model (environment-artist)

| Model | Purpose | Size (native, placed at 1.5) | Materials | Silhouette | Pivot, anchors, collision |
| --- | --- | --- | --- | --- | --- |
| `wet_floor_sign.glb` (and `wet_floor_sign.tscn`) | explains the OBS-03 spill and marks it from the camera; reusable wherever OBS-03 appears (floors 10, 17, 20, 28) | 0.30 wide × 0.55 tall × 0.30 deep when open (in the room 0.45 × 0.83 × 0.45 m) | panels `paper_highlight` #f5c842 (yellow = attention), `ink_outline` #5a3217 edges; on the +Z panel a cream `paper_warm` plate with a chunky ink "slipping figure" pictogram modelled as raised flat shapes, no text; a `brass_dark` hinge pin at the top | **a folded A-frame "caution" sign**, two panels leaning together, a rounded top with a hand slot cut through it, panels slightly tapered toward the top, thick enough to read as cardboard-plastic. Must read as a floor sign, not a tent card or a cone, from the 22 m overview: the yellow triangle seen from above-front is the read | pivot at bottom centre (0, 0, 0); front panel faces +Z; scene: `Model` plus one `BoxShape3D` 0.30 × 0.55 × 0.30 at (0, 0.275, 0) |

### Revision 2: planters split from the existing lounge art, and one new model (environment-artist)

The only plants in the project are baked into the lounge shell's `decor_lounge_planters.glb` (18 plant groups in one GLB, source `features/world/assets/environments/office/source/office_modular_library.blend`), and the arched shell has none. No new plant modelling is needed: export four of those plant groups as standalone object GLBs with their pivot at the pot's bottom centre, and give each one scene. The coat stand is the only genuinely new model.

| Model | Source or purpose | Size (native, placed at scale 1) | Materials | Silhouette | Pivot, collision |
| --- | --- | --- | --- | --- | --- |
| `planter_snake.glb` / `.tscn` | re-export of `LoungePlanters_BackRightSnake` | pot 0.52 × 0.51, plant 1.19 tall | as in the lounge art (pot, soil, upright blade leaves) | upright snake-plant blades in a squat pot | bottom centre of the pot; `BoxShape3D` 0.52 × 0.49 × 0.51 at y 0.245 |
| `planter_snake_slim.glb` / `.tscn` | re-export of `LoungePlanters_LeftSnake` | pot 0.36 × 0.36, plant 1.13 tall | as in the lounge art | a narrow tall snake plant | bottom centre; box 0.36 × 0.42 × 0.36 at y 0.21 |
| `planter_bush.glb` / `.tscn` | re-export of `LoungePlanters_RightTallBush` | pot 0.58 × 0.60, leaves 0.83 × 0.99, 1.49 tall | as in the lounge art | a round leafy bush in a tall pot | bottom centre; box 0.58 × 0.75 × 0.60 at y 0.375 |
| `planter_palm.glb` / `.tscn` | re-export of `LoungePlanters_FrontLeftPalm` | pot 0.74 × 0.76, 2.61 tall, fronds spreading about 1.4 m | as in the lounge art | a tall palm with arching fronds | bottom centre; box 0.74 × 0.58 × 0.76 at y 0.29 (pot only; fronds walk-under) |
| `coat_stand.glb` / `.tscn` (new) | a visitor's coat stand by the lift; reusable on lobby floors | 0.45 wide × 1.80 tall × 0.45 deep, placed at scale 1 | `wood_warm` #a86e3c pole and four-foot base, `wood_ink_trim` #5a3a22 ring and foot caps, `brass` #c9a24a hook tips, `ink_outline` edges; one hung coat in `cloth_terracotta` #b5623f and an optional hat in `kraft_dark` #8e6438 | a turned wooden pole on a cross base with four curved hooks at the top, one coat hanging on the +Z side so it reads at the overview camera; must not read as a lamp (no shade) or a person (the coat is a simple draped shape, no head) | pivot at bottom centre; box 0.40 × 1.80 × 0.40 at y 0.90 |

**Interim, if the re-exports are not ready:** the set-dresser may instance `decor_lounge_planters.glb` once per planter with Editable Children, hide every plant group except the wanted one, offset the instance so the pot lands on the spec position (native pot centres: BackRightSnake (2.95, -4.685), LeftSnake (-6.60, -0.30), RightTallBush (6.23, -2.35), FrontLeftPalm (-6.36, 3.63)), and add a floor-owned `StaticBody3D` box per pot. This is how the mock-up was made. It loads the whole 18-plant GLB seven times, so it should be replaced when the split exports exist.


### New object scenes from existing GLBs (set-dresser or environment-artist, per `objects.txt`)

| Scene | GLB | Contents |
| --- | --- | --- |
| `record_card.tscn` | `record_card.glb` (PRP-01) | `Model`; an empty `Text` `Label3D` at `record_card_label_anchor` (Fredoka, ink, `font_size` 56, `pixel_size` 0.0011, like `badge_token.tscn`) for later floors that write on cards; no collision |
| `floor_spill.tscn` | `floor_spill.glb` (OBS-03) | `Model`; `Body` `StaticBody3D` with one `BoxShape3D` 1.0 × 0.2 × 0.55 at (0.02, 0.1, 0) covering the puddle's core so the player walks round it (the obstacle's job; same role as floor 1's trolley collision); no `Text` |
| `filing_cabinet.tscn` | `filing_cabinet.glb` | `Model`; one `BoxShape3D` 0.50 × 1.11 × 0.57 at (0, 0.555, 0.015) |
| `file_folder.tscn` | `file_folder.glb` | `Model` only; no collision |

### Floor-owned material

`cloth_cream_linen` #e6dbc0, roughness 0.9, as a `StandardMaterial3D` sub-resource in the floor scene (see Finishes).

## Decisions and open questions

| Topic | Decision and recommendation |
| --- | --- |
| **R10 camera distance (open, user)** | Designed for the fixed overview camera (about 21 m to the desk), the only camera on this branch. The mock-up also shows the captions legible at 11.5 m (BLS-72 follow) and 6.5 m (inspect), **assuming those cameras keep the overview's -60° pitch**. The flat captions are read about 30° off-axis; under a camera lower than about 30° above the floor they would foreshorten to nothing (seen in a level test view). **Recommendation:** score R10 at the overview until BLS-72 lands, then re-render at 11.5 m; if the follow camera is shallower, stand the captions upright on the housing front instead |
| Caption words | The guide calls the pair "live counter" and "intake counter", and each challenge renames the variables (signed/copy, stock/saved, queue/snapshot, visitors/intake). Fixed captions "LIVE" and "COPY" fit all four challenges and match the board's "COPYING VALUES"; "INTAKE" (6 letters) does not fit the housing at this size. **Recommendation:** keep LIVE and COPY fixed; the code panel shows each challenge's variable names. If the user wants per-challenge names, that is puzzle code, not layout |
| Sign-in cards (counted or not) | No step places or counts cards; values are set in code (4, 3, 2, 7 at most 9). Three blank cards show where guests sign in without suggesting a number. **Recommendation:** keep 3, uncounted. If a later puzzle pass decides cards must be placed to match the live count, change to 9 cards in a fan and add a drop tray beside LIVE; that would be a mechanic, so it needs the user's decision first |
| "Dry strip around the desk" | **The dry strip is round the front of the spill, not between the spill and the desk.** The spill sits 0.24 m from the desk end (floor-checker), too narrow to walk, which keeps "beside the desk" true and makes the spill a real block. The player leaves the lift, walks along the open floor in front of the spill and its sign (z 0.45 and forward) and turns up to the desk front. **Recommendation: still no floor arrows.** After revision 1 the dry way is the widest open floor in the room (2 m or more), about 0.3 m longer than the direct line, and the yellow sign at the spill's front marks the turn; arrows would add a fourth floor colour for a route the eye already reads. Add four sage `floor_arrow`s (z 0.9, x -5.0 to -2.0, then one at (-1.0, 0.0085, 0.6) pointing -Z) only if a play test shows players walking into the spill |
| FUR-02 chairs as decor | Floor 3's asset row lists no chairs, but a log desk with no clerk seat reads as a stand-up counter and a sign-in table needs seats. Existing models only, re-seated in cream, so no new asset. Nothing on this floor counts chairs. **Recommendation:** keep |
| Spill collision | The guide says the spill "blocks" the path, so the spill scene gets a low box collision (like floor 1's trolley). **Recommendation:** keep; if the movement code later wants a slow zone instead, that is a mechanic for the puzzle team |
| Open front | Revision 1 moved the groups forward; revision 2 frames what is left. The front-centre (x -2 to 4, z 1.5 to 4.45) stays open on purpose: it is the dry way round the spill and the lift approach, and the only open floor large enough to read as circulation. The palm and coat stand at the front-left and the window snake at the front-right close its corners, so the band reads as a framed lobby floor. **Recommendation:** add nothing on the open floor; if a critic still reads it as bare, a third, smaller rug would add a fourth sage piece (R8), so a better option is a low bench against the front-left wall between the coat stand and the palm |
| Group scale 1.5 | Same as floors 1 and 2, so the desk, counters and chairs match their size across the lobby chapter |
| Props test | Recommend `features/world/tests/unit/objects/test_floor_03_props.gd`, a headless `SceneTree` script like floors 1-2: exactly 2 `numeric_counter`s at their spots with captions LIVE and COPY and starting "0"; exactly 3 `record_card`s face up on the sign-in table and no guest, badge or visitor tokens, number tokens or paper trays; 1 desk, 1 spill and 1 wet-floor sign at their spots; every straight line from the lift landing to the LIVE counter front crossing the spill's or the sign's collision; the sign-in chairs 0.45 m or more behind the table; the cream seat overrides; every collision box inside the usable area (x -6.6 to 6.6, z -5.0 to 4.45), overlapping no other box, and the lift landing (x -6.6 to -5.45, z 0.1 to 1.7) clear; revision 2 adds: seven planters and one coat stand at their spots, each pot against a wall or corner, none inside the dry strip (x -2.2 to 1.1, z 0.43 to 2.43), the spill or the lift landing |

### Revision 1 (room-critic 3.8: R5 = 3, R6 = 3)

Everything not listed is unchanged. All positions are world positions unless marked local.

| Piece | Revision 0 | Revision 1 | Why |
| --- | --- | --- | --- |
| `LogDesk` group (desk, clerk chair, counters, captions, desk-top items) | origin (0, 0, -2.0) | (0, 0, -1.25); desk z -1.75 to -0.64, counters at z -0.875 | R6: fills the empty front |
| `LiveCounter/Caption`, `IntakeCounter/Caption` | local (0, 0.39, 0) | local (0, 0.40, -0.02) | optional critic note: letter bottoms clear the front frame |
| `Spill` group (spill, sign) | origin (-1.75, 0, -1.15); spill z -2.00 to -0.36; sign z -0.78 to -0.33 | (-1.75, 0, -0.4); spill z -1.25 to 0.39; sign z -0.03 to 0.43 | moves with the desk; still blocks every straight line from the lift to LIVE (see "Top-down plan") |
| `SignIn` group | origin (-4.5, 0, -2.0) | (-4.5, 0, -1.25) | R6 |
| `SignIn/Rug` | local (0, 0, -0.25), scale 0.9; z -3.60 to -1.15 at the old origin | local (0, 0, -0.35), scale (0.9, 0.9, 1.0); z -3.14 to -0.41 (front edge 0.51 m from the lift landing) | R5: the back edge reaches 0.28 m past the moved chairs; the right edge stays at x -2.67 and the 0.47 m gap to the spill holds |
| `SignIn/ChairLeft` | local (-0.75, 0, 0), 90°, at the table's left end | local (-0.3, 0, -0.8), 0°, behind the table facing +Z; world (-4.95, 0, -2.45) | R5: 0.47 m leg room (was 0.09) |
| `SignIn/ChairRight` | local (0.75, 0, 0), -90°, at the table's right end | local (0.3, 0, -0.8), 0°; world (-4.05, 0, -2.45) | R5 |
| `SignIn/FloorLamp` | local (0, 0, -0.6) | local (-0.9, 0, -1.0); world (-5.85, 0, -2.75), the rug's back-left corner | frees the space behind the table for the chairs |
| `Records` group (cabinets and their top items) | origin (4.9, 0, -4.5); cabinet backs z -4.90 | (4.9, 0, -4.55); backs z -4.95 | R5 tidy: 0.05 m, not the critic's 0.07, to keep the origin on the 0.05 m grid; 0.09 m from the wainscot |
| `Records/Box` | local (-0.8, 0, 0.1); back z -4.71 | local (-0.8, 0, -0.05); world (3.7, 0, -4.625); back z -4.99 | back in line with the cabinets (0.03 m behind them, 0.06 m from the wainscot) |
| `Waiting` group (chairs, side table, magazines) | origin (5.6, 0, 1.4) | (5.6, 0, 2.4) | R6 |
| `Waiting/FloorLamp` | local (0, 0, -1.0); world z -0.1 | local (0, 0, -1.1); world (5.6, 0, 0.75) | 1.0 m forward with the group, plus 0.15 m so it stands 0.14 m off the new rug |
| `Waiting/Rug` | none | new: `rug.tscn`, local (0, 0, 0), 90°, scale 0.6; x 4.78 to 6.42, z 1.18 to 3.62 | optional critic note adopted: anchors the waiting zone (R1); sage stays three kinds of piece (R8) |

Not satisfied exactly: the cabinets move 0.05 m, not 0.07 m (grid); the spill's front reaches z 0.39 (the sign's front 0.43), the critic's "about +0.43"; the rug's back edge is -3.14, not -3.15, because a scale of 1.0 on z keeps the rug's native proportions on that axis and its local position on the grid. Expected scores after revision 1: R1 4, R2 5, R3 5, R4 4, R5 4, R6 4, R7 4, R8 4, R9 4, R10 4.

### Revision 2 (room-critic 4.2; the user asked for a less empty room)

Everything not listed is unchanged. World positions unless marked local.

| Piece | Revision 1 | Revision 2 | Why |
| --- | --- | --- | --- |
| `SignIn/Rug` | local (0, 0, -0.35), scale (0.9, 0.9, 1.0); x -6.33 to -2.67, z -3.14 to -0.41 | local (-0.1667, 0, -0.4), scale (0.761, 0.9, 1.028); x -6.30 to -3.20, z -3.25 to -0.45 | critic polish: the rug no longer overhangs past the right chair, and the back edge clears the chairs by 0.39 m; the gap to the spill grows to 1.0 m |
| `Waiting/Rug` | scale 0.6; z 1.18 to 3.62 | scale (0.692, 0.6, 0.6); z 0.99 to 3.81 | critic polish: the rug reaches the lamp and runs past the front chair |
| `LogDesk/PaperStack` | local (-0.45, 0.623, -0.15) | local (-0.45, 0.623, -0.2) | critic polish: further back from the LIVE caption |
| `LogDesk/FileFolder` | local (0.45, 0.62, -0.2) | local (0.45, 0.62, -0.3) | critic polish: no longer shows behind the COPY caption |
| `Planters/CornerBushLeft` | none | `planter_bush`, (-6.25, 0, -4.55), 0°, scale 1, pot collision | fills the back-left corner |
| `Planters/BoardSnakeLeft`, `BoardSnakeRight` | none | `planter_snake`, (±2.75, 0, -4.6), 0°, scale 1, pot collision | frames the board and desk axis (R2) |
| `Planters/CornerBushRight` | none | `planter_bush`, (6.2, 0, -4.5), 0°, scale 1, pot collision | fills the back-right corner by the records |
| `Planters/LiftSnake` | none | `planter_snake_slim`, (-6.4, 0, -0.2), 0°, scale 1, pot collision | frames the lift's back side |
| `Planters/WindowSnake` | none | `planter_snake_slim`, (6.25, 0, 4.1), 0°, scale 1, pot collision | the plant beside the waiting group |
| `Planters/CornerPalm` | none | `planter_palm`, (-6.2, 0, 3.95), 0°, scale 1, pot collision | fills the front-left corner |
| `Planters/CoatStand` | none | `coat_stand` (new model), (-6.25, 0, 2.15), 0°, scale 1, collision | the visitor-nook story at the lift |

Hard constraints re-checked: the lift landing is clear (0.12 m to the lift snake, 0.23 m to the coat stand, 0.55 m to the rug); nothing new stands in the dry strip or on the spill, and the spill, sign and desk did not move, so every lift-to-LIVE line still crosses the spill or the sign (revision 1's check holds); every pot is inside x ±6.6 and z -5.0 to 4.45 and clear of pilaster feet and heater cabinets; no planter or the coat stand is between the camera and the counters, captions or cards, and the board, banner, clock and emblem stay unblocked in `rev3_cam.png`.

Not satisfied exactly: the planters need four re-exports and the coat stand a new model before they can be built cleanly (an interim with the lounge GLB is described under Missing models); the front-centre stays open by design (see "Open front"); the sign-in rug's local x (-0.1667) is off the 0.05 m grid so its world edges land on it. Expected scores after revision 2: R1 5, R2 5, R3 4, R4 4, R5 5, R6 5, R7 4, R8 4, R9 5, R10 4 (4.5).

### Revision 3 (built 2026-12-26; room-critic 4.0: R6 = 3, R10 = 3)

Only these changes are built on top of revision 1. Where they differ from revision 2, this section wins.

| Node | Revision 1 | Revision 3 | Why |
| --- | --- | --- | --- |
| `LogDesk/FileFolder` | local (0.45, 0.62, -0.2) | local (0.45, 0.62, -0.3) | R10: no longer shows behind the COPY caption |
| `LogDesk/PaperStack` | local (-0.45, 0.623, -0.15) | local (0, 0.623, -0.2) | R10: in the gap between the counters; revision 2's spot put more white behind LIVE |
| `Planters/CornerBushLeft` | - | `floor_planter.tscn` at (-6.2, 0, -4.55) | R6: fills the back-left corner |
| `Planters/CornerFrontLeft` | - | `floor_planter.tscn` at (-6.2, 0, 3.85) | R6: fills the front-left corner |

`Planters` sits at the origin at scale 1 and uses the existing `floor_planter.tscn`, so no re-exported planter is needed.
