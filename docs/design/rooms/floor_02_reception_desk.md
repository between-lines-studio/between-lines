# Floor 2: Reception Desk, room layout

| Detail | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_02_reception_desk.tscn` |
| Room shell and lighting | `room_shell_lounge.tscn` (`RoomShellLounge`), `lighting_afternoon.tscn` (`LightingAfternoon`, lamps tinted cool white #e8f0ff in the floor scene), `PreviewCamera`, `Flicker` (keep as is) |
| Theme | `features/world/resources/office/themes/floor_02_reception_desk.tres` (walls white #ebf0f7, tiles cool grey, trim blue #668db0) |
| Concept | Reassignment |
| Floor manager | Hana (`hana.tscn`, node `Hana` at the floor root, scale 1.34, `seated` and `using_computer` on) types at a laptop in her own cubicle, at (4.1, 0.12, -3.6), facing the camera. `Props/ManagerCubicle` at (4.1, 0, -2.9), scale 1.5, copies floor 1's `DirectorCubicle`: desk, chair, back and side partitions, folder and laptop. Added 2026-12-26 by user request |
| Status | Approved and built (floor-checker 0 errors, quality review passed). Fix round 1 after the room-critic (4.0): a floor-only blue for the rug and arrows (R8), and outlined, raised counter captions (R10). The guest counter became a sign-in monitor (`guest_monitor`) on 2026-12-26 by user request |
| Test | `features/world/tests/unit/objects/test_floor_02_props.gd` (not in the repository yet, checked 2026-12-26) |

## Story

**A bright, freshly painted lobby reception where the staff keep the day's numbers current: blue floor arrows lead from the lift past the check-in board and badge reader to a long white counter showing the guest and form counts, and three waiting chairs with their seat display sit by the glass wall, while the company sign above keeps flickering.**

Every changing value has exactly one home that shows it, and reassigning a variable replaces what that home shows: the guest counter and the form counter on the reception counter, the badge tray beside them, and the chair display by the chairs. Nothing accumulates.

**Accent colour:** lobby blue #668db0 (the theme's `theme_trim`). It appears three times: the floor arrows (the obstacle's path), the reception counter's front panels, and the waiting rug's field.

## Challenge walkthrough

Each step of the floor-2 challenges, as the player does it, and the physical spot it uses. This is interior layout only; the puzzle code that changes the displays and moves badges is not part of this spec.

| Challenge | Step | Object or spot | World position | Starting state |
| --- | --- | --- | --- | --- |
| obstacle | "a lobby sign flickers; follow the floor markings to the counter" | `RoomShellLounge/Decor/CompanySign` flickers (existing `Flicker` player); `FloorMarkings/Arrow1`-`10`, blue chevrons from the lift to the front of the counter | arrows along z 0.9 from x -5.8 to -1.0, then up the centre line at x 0 from z 0.9 to -0.7 | flickering; arrows always on |
| C1 `guests = 2`, `guests = 5` | "set the counter to two, then update it to five" | `Reception/GuestCounter` (the visitor counter, a sign-in monitor headed "GUESTS", UI-02) on the centre of the counter | (0, 1.32, -1.63) | shows "0" |
| C2 `badges = 1` | "set one badge on the counter" | take a badge from `CheckIn/BadgeTable`, tap it on `Reception/BadgeReader` (on the way), set it in `Reception/BadgeTray`, the long tray marked "B" on the counter's left half | supply (-4.2, 0.45, -0.5); reader (-2.625, 0, -1.55); tray (-1.35, 1.34, -1.63) | supply 5 badges; tray empty, showing its "B" |
| C2 `badges = 4` | "replace it with four" | the one badge goes back to the supply, and four badges lie side by side in the same tray | tray spots: see "Drop positions" | - |
| C3 `chairs = 6`, `chairs = 3` | "set six chairs on the display, update the display to three" | `Waiting/ChairCounter` (UI-02) on the waiting table at the head of the chair row, caption "C" | (4.25, 0.45, -1.65) | shows "0" |
| C4 `forms = 0`, `2`, `5` | "follow each update on the form counter" | `Reception/FormCounter` (UI-02) on the counter's right half, caption "F" | (1.35, 1.32, -1.63) | shows "0" |

The preview camera is fixed, and every display, the badge tray, the reader and the supply face it, so each update is seen in place. All four homes are in the one camera view (checked in `mock_camera.png`).

## Sources

| Guide | What it asks for |
| --- | --- |
| `floor-asset-guide.md`, floor 2 row (line 47) | theme "brighter white and blue"; ENV-01 (shell), FUR-01 (desk and counter), FUR-02 (visitor and office chairs), SEC-01 (badge reader), PRP-01 (badges), UI-01 (board), UI-02 (counter displays). Material variant: a cleaner, brighter counter finish. Reuse the badge reader model. Flickering sign uses UI-01, animated in Godot |
| `floor-asset-guide.md`, "Flickering lights" | floor 2's `Flicker` player drops `Decor/CompanySign/Text` from amber to dull amber on an 8 s loop. Already built; keep it |
| `floor-challenge-guide.md`, Floor 2 | Objective: keep visitor counts current as guests arrive. Concept: reassignment. Props: visitor counter, badge reader, reception board. Obstacle: a lobby sign flickers; follow the floor markings to the counter |
| C1 Act | set the counter to 2, then update it to 5 |
| C2 Act | set one badge on the counter, replace it with four |
| C3 Act | set six chairs on the display, update the display to three |
| C4 Explain | follow each update (0, 2, 5) on the form counter; earlier values are gone |
| `interior-style-guide.md` | rules R1-R10, decor kit, score 4 or more on every rule |

What the guides need that the room lacked: floor markings, an object scene for the badge reader and a bright desk finish. All three now exist (`floor_arrow`, `badge_reader.tscn`, the floor-owned desk overrides; see Missing).

## Room measurements

From `tools/world/measure_room.gd -- 2` and `measure_objects.gd`. Floor 2 uses the same lounge shell as floor 1, so every wall, opening, planter and wall-decor position matches floor 1's spec. Metres; +Y up, -Z the back wall, +Z toward the camera.

| Feature | Where |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45; tile top at y 0.008 exactly (no editor offset on the floor) |
| Usable area | x -6.7 to 6.7, z -4.95 to 4.45 |
| Main entrance | elevator in the left wall, opening z 0.1 to 1.7 at x -6.8. Its floor number reads "2" |
| Left wall gaps | windows, not doors: z -1.3 to -0.5 (base to y 1.10) and z 2.8 to 3.6 |
| Right wall | framed glass wall z -3.85 to 3.45 on a 1.0 m base |
| Back-wall decor | floor board x -2.15 to 2.15, y 1.73 to 4.28 ("FLOOR 2 · RECEPTION DESK", "REASSIGNMENT"); company sign "BYTEWORKS INC." y 4.72 to 5.28, the flickering obstacle; department banner "LOBBY & ADMIN" x -6.2 to -3.8, y 2.30 to 2.80; clock x -5.36 to -4.64; lobby chapter emblem x 4.20 to 5.64 at (4.92, 3, -5.07) |
| Planters | back left: fern x -6.84 to -5.95, bowl x -5.23 to -4.36, bush x -3.56 to -2.41, all z -4.94 to -4.05. Back right: snake x 2.67 to 3.21 (z to -4.43), bush x 5.04 to 5.95, fig x 5.66 to 6.69 (z to -3.99). Right wall: a planter run from x 5.65 to 6.72, z -4.06 to 4.03. Left: snake x -6.78 to -6.42, z -0.48 to -0.12; trail and palm x -6.84 to -5.18, z 2.50 to 4.19 (fronds from y 1.84) |
| Living wall | left wall, x -6.87 to -6.62, z -5.02 to -2.80 |
| Preview camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. A token is about 15-25 px; letters must be large glyphs |
| Editor transform overrides | none found. The only transform in the floor scene is `ChapterEmblem` at (4.92, 3, -5.07), the lounge layout's emblem spot. `RoomShellLounge/Floor` has no offset |

### Object sizes

Native sizes from `measure_objects.gd`. Every group is placed at **scale 1.5**, so the second column is what stands in the room. The floor arrows are the exception (scale 1).

| Model | Native w × h × d | At 1.5 | Notes |
| --- | --- | --- | --- |
| `office_desk` | 1.46 × 0.90 × 0.74 | 2.19 × 1.35 × 1.11 | counter ledge on +Z: local x ±0.73, top y 0.89, z 0.09 to 0.41; counter anchor (0, 0.8825, 0.25); collision box 1.46 × 0.90 × 0.74 at local z 0.04. Materials `wood_warm`, `kraft_body`, `kraft_dark`, `wood_ink_trim`, `ink_outline`, `brass` |
| `badge_reader` | 0.30 × 0.95 × 0.30 | 0.44 × 1.43 × 0.44 | floor-standing pedestal reader, panel facing +Z; no anchors; object scene `badge_reader.tscn` (box collision) |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32 | screen label anchor (0, 0.21, 0.065); flat top at y 0.368 |
| `guest_monitor` | 0.56 × 0.43 × 0.30 | 0.84 × 0.65 × 0.45 | screen tilted back 30°; number area 0.34 × 0.219 at (0.057, 0.2253, -0.005), header band 0.45 × 0.056 at (0, 0.3564, -0.0789) |
| `display_board` | 1.22 × 1.86 × 0.52 | 1.83 × 2.80 × 0.78 | z -0.30 to 0.22 (feet); label anchor y 1.06 |
| `paper_tray` | 0.33 × 0.08 × 0.27 | 0.50 × 0.12 × 0.40 | contents anchor y 0.02; tall side on -Z |
| `badge_token` | 0.13 × 0.02 × 0.20 | 0.195 × 0.03 × 0.30 | flat ID card, clip toward -Z |
| `low_table` | 0.92 × 0.31 × 0.52 | 1.38 × 0.46 × 0.78 | top anchor y 0.30 |
| `visitor_chair` | 0.48 × 0.79 × 0.50 | 0.72 × 1.18 × 0.75 | z -0.27 (backrest) to 0.23 |
| `rug` | 2.72 × 0.025 × 1.82 | 4.07 × 0.04 × 2.72 | `cloth_sage` field, `paper_warm` border |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.56 × 2.11 × 0.56 | `cloth_sage` shade |

## Top-down plan

One character is 0.25 m. x runs from -7.15 (left) to 7.15 (right), and each row's z is printed on the right. Back wall at the top, camera side at the bottom. `:` outlines the four zones (outlines snap to the 0.25 m grid, so neighbouring outlines can touch; the real gaps are in "Routes and sight lines").

```text
####################FFFFFFFFFFFFFFFFFF####################  z -5.25
#vppp   ppp   ppppp                    ppp      pppppppp #  z -5.00
#vppp   ppp   ppppp                    ppp      pppppppp #  z -4.75
#vppp   ppp   ppppp                    ppp      pppppppp #  z -4.50
#vppp   ppp   ppppp                             pppppppp #  z -4.25
#v              :::::::::::::::::::::::             pppp g  z -4.00
#v              :                     :             pppp g  z -3.75
#v              :                     :             pppp g  z -3.50
#v              :                     :             pppp g  z -3.25
#v              :                     :             pppp g  z -3.00
#      ::::::::::                     :             pppp g  z -2.75
#      :BBBBBBBB:  DDDDDDDDDDDDDDDDDDD:             pppp g  z -2.50
#      :BBBBBBBB:  DDDDDDDDDDDDDDDDDDD::::::::::::::pppp g  z -2.25
#      :BBBBBBBB:  DDbbbbbnnnnnDffffDD::~~LcccccL~~:pppp g  z -2.00
#      :BBBBBBBB:RRDDbbbbbnnnnnDffffDD::~~LcccccL~~:pppp g  z -1.75
w      :        :RRDDbbbbbnnnnnDffffDD::~~LLLLLLL~~:pppp g  z -1.50
w      :        :                     ::~~~~~~~~~~~:pppp g  z -1.25
w      : KKKKKK :           ^^        ::~~~~~~VVVV~:pppp g  z -1.00
w      : KKKKKK :           ^^        ::~~~~~~VVVV~:pppp g  z -0.75
#pp    : KKKKKK ::::::::::::::::::::::::~~~~~~VVVV~:pppp g  z -0.50
#pp    : KKKKKK :           ^^         :~~~~~~~~~~~ppppp g  z -0.25
E::::::::::::::::           ^^         :~~~~~~VVVV~ppppp g  z +0.00
E:    :                                :~~~~~~VVVV~ppppp g  z +0.25
E:    :                                :~~~~~~VVVV~ppppp g  z +0.50
E:  >>: >> >> >> >> >>  >>  ^^         :~~~~~~VVVV~ppppp g  z +0.75
E:  >>: >> >> >> >> >>  >>  ^^         :~~~~~~VVVV~ppppp g  z +1.00
E:    :                                :~~~~~~VVVV~ppppp g  z +1.25
E:    :                                :~~~~~~~~~~~ppppp g  z +1.50
#:    :                                :~~~~~~~~~~~ppppp g  z +1.75
#::::::                                :       **  ppppp g  z +2.00
#                                      :       **  ppppp g  z +2.25
#pppp                                  :       **  ppppp g  z +2.50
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
| `F` | floor board on the back wall (the flickering company sign is above it) |
| `p` `v` | shell planters; living wall |
| `>` `^` | floor arrows (the obstacle's path): along z 0.9 toward +X, then up the centre line toward the counter |
| `B` `K` | reception board "VISITOR CHECK-IN" (UI-01); badge supply table with five badges (PRP-01) |
| `R` | badge reader pedestal (SEC-01) at the counter's left end |
| `D` `b` `n` `f` | long reception counter of two desks (FUR-01); badge tray "B" (C2); guest monitor "GUESTS" (C1, UI-02) on the centre line; form counter "F" (C4, UI-02) |
| `~` `L` `c` `V` `*` | blue rug; waiting table with the chair display "C" (C3, UI-02); three visitor chairs (FUR-02); floor lamp |

## Zones

| Zone | Job | Anchor | Contents | Footprint |
| --- | --- | --- | --- | --- |
| 1 Arrival | where the player steps out of the lift and picks up the path while the sign flickers | the elevator (wall feature) and the first floor arrows | the start of the arrow path; nothing else, so the lift front stays open | x -6.75 to -5.45, z 0.2 to 2.05 |
| 2 Check-in | C2's start: badges are issued here; it is also the "reception board" | `CheckIn/DisplayBoard` "VISITOR CHECK-IN" | board, badge supply table in front of it with five badges | x -5.25 to -3.15, z -2.7 to 0.05 |
| 3 Reception | the focal point: the visitor counter on the centre line, with every reassigned value except the chairs | the long reception counter (two desks) on the centre line under the floor board | counter, guest monitor "GUESTS" in the middle, badge tray "B" on the left half, form counter "F" on the right half, badge reader at the left end, the arrow path ending in front | x -2.95 to 2.4, z -4.0 to -0.4 |
| 4 Waiting | C3: the seats and their display | the blue rug | rug, three visitor chairs in one row facing the room, the waiting table at the head of the row holding the chair display "C", floor lamp at the front end | x 2.8 to 5.6, z -2.25 to 2.85 |

Zones are at least 0.4 m apart: Check-in to Reception 0.44 m (board edge x -3.29 to the reader x -2.85), Reception to Waiting 0.69 m (counter end x 2.21 to the rug x 2.89).

## Layout

Every group is scaled 1.5 (`Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, x, y, z)`) except `FloorMarkings` (scale 1). Group positions are world positions. Child positions and turns are local to the group (multiply positions by 1.5 for world offsets). All positions are on a 0.05 m grid except the badge drop spots and the desk pair (±0.74, to leave a 0.02 m gap between their collision boxes).

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local position | World centre | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Reception` (0, 0, -2.0) | `DeskLeft`, `DeskRight` | `office_desk.tscn`, bright finish (see Finishes) | FUR-01 | one long reception counter, focal point | (-0.74, 0, 0), (0.74, 0, 0) | x -1.11 and 1.11, z -2.0; together x -2.21 to 2.21, z -2.50 to -1.39 | 0° | counter ledge on +Z | yes |
| | `GuestCounter` | `guest_monitor.tscn` | UI-02 | C1 the visitor counter ("guests"), a sign-in monitor whose `Title` reads "GUESTS" and `Text` shows the number, on the centre line across the two ledges | (0, 0.8825, 0.25) | (0, 1.32, -1.63) | 0° | +Z | no |
| | `FormCounter` | `numeric_counter.tscn` | UI-02 | C4 the form counter ("forms") | (0.9, 0.8825, 0.25) | (1.35, 1.32, -1.63) | 0° | +Z | no |
| | `FormCounter/Caption` | `Label3D` | - | "F", flat just above the counter's top, ink outline | (0, 0.39, 0), -90° about X | (1.35, 1.91, -1.63) | - | up | no |
| | `BadgeTray` | `paper_tray.tscn`, scale (2, 1, 1) | drop spot | C2: the badge spot "on the counter", long enough for four badges side by side; starts empty | (-0.9, 0.8915, 0.25) | (-1.35, 1.34, -1.63); x -1.85 to -0.85 | 0° | tall side on -Z | no |
| | `BadgeTrayLabel` | `Label3D` (floor-owned, a sibling of the tray, not a child, so the tray's stretch does not widen the letter) | - | "B", flat on the tray floor | (-0.9, 0.9135, 0.25), -90° about X | (-1.35, 1.37, -1.63) | - | up | no |
| | `BadgeReader` | `badge_reader.tscn` (new scene from the existing GLB) | SEC-01 | where a badge is checked on its way from the supply to the tray; stands at the counter's left end, front in line with the counter front | (-1.75, 0, 0.3) | (-2.625, 0, -1.55); x -2.85 to -2.40, z -1.77 to -1.33 | 0° | panel on +Z | yes |
| `CheckIn` (-4.2, 0, -2.0) | `DisplayBoard` | `display_board.tscn`, Editable Children on | UI-01 | the reception board; `Text` reads "VISITOR\nCHECK-IN" (only the text is overridden) | (0, 0, 0) | (-4.2, 0, -2.0); x -5.11 to -3.29, z -2.45 to -1.67 | 0° | +Z | yes |
| | `BadgeTable` | `low_table.tscn` | decor | badge supply table at the board's base | (0, 0, 1.0) | (-4.2, 0, -0.5); x -4.89 to -3.51, z -0.89 to -0.11, top y 0.45 | 0° (long side along x) | - | yes |
| | `BadgeToken1`-`5` | `badge_token.tscn` | PRP-01 | the badge supply, five flat ID cards in a row | (-0.3, 0.3, 1.0), (-0.15, 0.3, 1.0), (0, 0.3, 1.0), (0.15, 0.3, 1.0), (0.3, 0.3, 1.0) | x -4.65, -4.425, -4.2, -3.975, -3.75; y 0.45; z -0.5 | 0° | up, clip toward -Z | no |
| `Waiting` (4.25, 0, 0) | `Rug` | `rug.tscn`, field recoloured (see Finishes) | decor | waiting-zone anchor; accent 3 | (0, 0, 0) | x 2.89 to 5.61, z -2.04 to 2.04 | 90° (long side along z) | - | no |
| | `VisitorChair1`-`3` | `visitor_chair.tscn` | FUR-02 | the waiting seats; the room's only chairs | (0.4, 0, -0.4), (0.4, 0, 0.2), (0.4, 0, 0.8) | x 4.85; z -0.6, 0.3, 1.2; each x 4.51 to 5.26 | -90° | -X, toward the room (backs to the glass wall) | yes |
| | `WaitingTable` | `low_table.tscn` | decor | table at the head of the row, holding the chair display | (0, 0, -1.1) | (4.25, 0, -1.65); x 3.56 to 4.94, z -2.04 to -1.26 | 0° | - | yes |
| | `ChairCounter` | `numeric_counter.tscn` | UI-02 | C3 the chair display ("chairs") | (0, 0.3, -1.1) on the table top | (4.25, 0.45, -1.65) | 0° | +Z | no |
| | `ChairCounter/Caption` | `Label3D` | - | "C", flat just above the counter's top, ink outline | (0, 0.39, 0), -90° about X | (4.25, 1.04, -1.65) | - | up | no |
| | `FloorLamp` | `floor_lamp.tscn`, shade recoloured cream | decor | marks the front end of the row | (0.4, 0, 1.6) | (4.85, 0, 2.4); x 4.57 to 5.13, z 2.12 to 2.68 | 0° | - | yes |
| `FloorMarkings` (0, 0, 0), scale 1 | `Arrow1`-`7` | `floor_arrow.tscn` (new model and scene), blue fill overridden to `paint_lobby_blue_floor` (see Finishes) | decor (part of the obstacle) | the path out of the lift, pointing +X | (-5.8, 0.0085, 0.9), (-5.0, ...), (-4.2, ...), (-3.4, ...), (-2.6, ...), (-1.8, ...), (-1.0, 0.0085, 0.9) | same (scale 1) | -90° (tip toward +X) | up | no |
| | `Arrow8`-`10` | `floor_arrow.tscn`, same override | decor | the turn and the last stretch up the centre line, pointing at the counter | (0, 0.0085, 0.9), (0, 0.0085, 0.1), (0, 0.0085, -0.7) | same | 0° (tip toward -Z) | up | no |

ENV-01 comes from the room shell. No staff chair, no guest or visitor tokens, and no paper stacks are placed (see Decisions).

Counted things:

- **Chairs:** exactly 3 `VisitorChair`s and no other chair, stool or bench in the room, so the real seats agree with C3's final value.
- **Badges:** exactly 5 `badge_token`s, all on `BadgeTable` at the start; the badge tray starts empty. No other card, tag or token is in the room.
- **Displays:** exactly 3: the `guest_monitor` titled "GUESTS" and 2 `numeric_counter`s with caption letters (F, C); one home per variable. Badges are counted by the tray, not by a display.
- **Forms:** counted only by the form counter. No paper stacks, trays of forms or leaflets anywhere, so nothing on the floor looks like a pile of forms to count.

**Captions.** The form and chair counters each have a `Label3D` named `Caption` as a child. The guest monitor has none: its screen carries the "GUESTS" title, and a flat letter would float over the tilted screen.

| Setting | Value |
| --- | --- |
| Font and colour | Fredoka, `modulate` #5a3217 ink |
| Outline | `outline_size` 14, `outline_modulate` #5a3217 (the same ink, so the letter reads bold) |
| Size | `font_size` 64, `pixel_size` 0.003 (a glyph about 0.14 m tall native, 0.21 m in the room) |
| Transform | counter-local (0, 0.39, 0), rotated -90° about X, so it lies face up with its top toward -Z |

The housing's top is at y 0.368 and 0.576 × 0.216 native, so the letter fits with about 0.04 m to spare front and back. At 0.39 it floats 0.022 above the top. At the first value, 0.372, the screen frame clipped the lower half of each letter in the camera view, and "C" nearly vanished on its sunlit housing (room-critic, fix round 1). With the raise and the outline, the critic's test renders show the whole letter at 4.5, 11.5 and 21 m. Lying flat, the camera sees it about 30° off-axis, the same as floor 1's tray letters. `BadgeTrayLabel` uses the same font, size and outline at its own position, (-0.9, 0.9135, 0.25), on the tray floor (the tray has no frame in front of it).

**Drop positions.** Where badges rest in the tray, for future puzzle logic. Reception-local (the tray is stretched, so the spots are not tray-local); badges lie flat, unturned.

| Step | Badges | Reception-local position(s) | World position(s) |
| --- | --- | --- | --- |
| C2 `badges = 1` | 1, centred | (-0.9, 0.9115, 0.25) | (-1.35, 1.37, -1.625) |
| C2 `badges = 4` | 4 side by side at 0.15 pitch | (-1.125, 0.9115, 0.25), (-0.975, ...), (-0.825, ...), (-0.675, 0.9115, 0.25) | x -1.69, -1.46, -1.24, -1.01; y 1.37; z -1.625 |

Fit: the stretched tray's floor is about 0.63 wide; four badges at 0.15 pitch take 0.58 (x -1.19 to -0.61 local), and each badge's 0.20 length fits the tray's 0.267 depth. Five supply badges means no step is solved by emptying the supply, and the replaced badge has somewhere to go back to.

## Routes and sight lines

| Check | Result |
| --- | --- |
| Elevator opening | fully clear (z 0.1 to 1.7); the first arrow is 1.0 m inside it |
| Arrow path | runs over open floor: the badge table's front edge (z -0.11) is 1.0 m from the arrows' centre line (z 0.9) and 0.76 m from their edges, and the last arrow (z -0.7) ends 0.5 m in front of the counter (z -1.39), where the player stands |
| Elevator to Check-in | open floor; table front at z -0.11 |
| Check-in to counter | supply table to the reader 0.66 m; board to the reader 0.44 m; the reader stands 0.2 m from the counter's end, inside the Reception group |
| Counter to Waiting | 0.69 m between the counter's right end (x 2.21) and the rug (x 2.89); the rug is walkable, and the open floor in front of the counter (z -1.39 to 4.45) is the main route |
| Behind the counter | 1.55 m between the desks' backs (z -2.50) and the back planters (z -4.05) |
| Leg room | chair fronts (x 4.51) face 1.6 m of open rug; the waiting table is 0.3 m from the first chair's side |
| Gaps between pieces | reader to counter 0.2 m (one group); chair to chair 0.18 m; chair backs to the right planters at least 0.39 m; lamp to the front chair 0.56 m and to the angled planter 0.52 m; waiting table to the tall bush planter 0.71 m |
| Rug | extends 0.35 m past the chair backs and 0.48 m past the front chair; the waiting table sits on its back edge |
| Focal point | the counter is centred on x = 0 under the floor board, between the matching pilasters, sconces and planters at x ±3.1; the guest counter is on the centre line, flanked by the tray (left) and the form counter (right) at matching distances (1.35 m). Only flat arrows lie between it and the camera |
| Back-wall decor | the board (2.80 m tall at z -2.0) is clear of the banner and clock in the camera's sight lines, as on floor 1; the counter (1.96 m at the top of the guest monitor) is under the floor board's bottom edge (1.73 m at the wall) in the camera's view, as in `mock_camera.png` |
| Labels | board text, the three displays and the four letters face the camera (+Z, or flat); the badges in the supply and the tray are flat and unhidden. Nothing stands in front of the chair display: the camera's sight line clears the chairs (1.18 m) by about 0.3 m |
| Planters and walls | no piece overlaps a planter, the living wall, a window base or the elevator. Every collision box stays inside x -6.7 to 6.7, z -4.95 to 4.45 (closest: chair backs at x 5.26) |
| Clear floor | the front half of the room (z 0 to 4.45), apart from the flat arrows and the lamp, is open: well over a third of the floor |

## Finishes

The material variant is set on the floor's own instances (Editable Children on the desk, rug, lamp and arrow instances, with surface material overrides on their `Model` meshes), never in the shared scenes. The mock-up recolours the same materials. One albedo renders as two colours here: up-facing surfaces catch the afternoon sun and sky far more than the upright counter fronts, so #668db0 came out #354c61 on the fronts but #9bc6e5 (shade) to #dfffff (sun) on the rug and #96c0df to #d2ffff on the arrows (room-critic, fix round 1). The floor-lying blue therefore has its own darker material, which renders #537292 in shade and #7da2c1 in sun and reads as the same lobby blue as the fronts (#4d6f8f was tried and was not dark enough).

| Piece | Material | Becomes | Why |
| --- | --- | --- | --- |
| `DeskLeft`, `DeskRight` | `wood_warm` | `counter_white` #eef1f5 (roughness 0.9) | the guide's "cleaner, brighter counter finish": white laminate top and body |
| | `kraft_body` | `paint_lobby_blue` #668db0 | front panels in the theme blue; accent 2 |
| | `kraft_dark` | `paint_lobby_blue_dark` #4d6f8f | panel shadows and edges, one step darker |
| | `wood_ink_trim`, `ink_outline`, `brass` | unchanged | keeps the cardboard outline style |
| `Rug` | `cloth_sage` (surface 0 of `Model/rug_body`) | `paint_lobby_blue_floor` #3a5672, roughness 1.0 | accent 3; sage is not in this floor's theme; the floor-only blue (see above) |
| `FloorLamp` | `cloth_sage` | `paper_warm` #f4ecd8 | neutral cream shade; keeps the accent to three uses |
| `Arrow1`-`10` | `paint_lobby_blue` (surface 0 of `Model/floor_arrow_body`, the fill) | `paint_lobby_blue_floor` #3a5672, roughness 1.0 | accent 1; surface 1 (`ink_outline`, the edge) stays |

**How the arrows get the floor blue.** Use a surface override on each arrow instance: Editable Children on `Arrow1`-`10` and their `Model`, with `surface_material_override/0` on `Arrow<N>/Model/floor_arrow_body` pointing at the one floor-owned `StandardMaterial3D` sub-resource `paint_lobby_blue_floor` (albedo #3a5672, roughness 1.0, `resource_name` "paint_lobby_blue_floor"), the same sub-resource the rug uses. Why this way:

- It is the pattern this floor already uses for the desks, rug and lamp, so the scene stays consistent.
- `material_override` on the mesh would repaint both surfaces and lose the ink edge.
- Changing `floor_arrow.glb` or `floor_arrow.tscn` would change the arrow for every future floor. Floors 9-11 may want their own lane colours, so the shared arrow keeps #668db0 and each floor picks its own floor blue.

If more floors end up overriding the arrow the same way, the environment-artist can later bake a darker floor material into the GLB and drop the overrides.

Everything else keeps its own materials (warm wood visitor chairs with terracotta seats, the wood and brass reader, the green board, the wood tables). Accent meanings hold: blue (information family) marks the path and the counter; no red, green or yellow is added.

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones with one job each (arrive, check in, the counter, wait), each with an anchor (lift and arrows, board, counter, rug), separated by open floor | 5 |
| R2 Focal point | the long white counter is centred under the floor board with the guest counter on the centre line and matching pieces either side; nothing tall in front | 5 |
| R3 Alignment | every piece is square to the walls; the counter, tray and both counters share the ledge line z -1.63; chairs evenly spaced; arrows on one line at 0.8 m pitch, with a 1.0 m step at the corner from Arrow7 (x -1.0) to Arrow8 (x 0) and one 90° turn | 5 |
| R4 Groupings | board with the supply table at its base; counter with its displays, tray and reader; chairs with rug, table and lamp. The counter has no chair (see Decisions) | 4 |
| R5 Clearance | lift opening fully clear; the arrow path is a walkway at least 1.5 m wide (z -0.11 to the open front); groups 0.44 m or more apart; chair backs 0.39 m from the planters | 4 |
| R6 Balance | tall pieces spread: board (left back), reader (left centre), lamp (right front), chairs (right). The counter's white mass sits on the centre line | 4 |
| R7 Restraint | decor is the rug, two tables and a lamp, plus the arrows; no paper or extra chairs, so nothing repeats a counted prop; the front half stays clear | 5 |
| R8 Palette | white, cool grey and one blue accent from the theme, repeated three times (arrows, counter fronts, rug). The floor-lying pieces use the darker `paint_lobby_blue_floor` so that, under the afternoon light, all three render as the same blue | 5 |
| R9 Storytelling | a lobby reception ready for visitors, with painted arrows that make sense because the sign above is failing | 5 |
| R10 Readability | three numeric displays and their single big letters face the camera; the letters sit above the housing tops with a bold ink outline, so no screen frame clips them and they read on sunlit housings; the badge tray letter matches them; badges are flat and unhidden; the floor board, banner, clock, emblem and the flickering sign stay visible | 5 |

## Missing

### Models (environment-artist)

| Model | Purpose | Native size | Materials | Silhouette | Anchors and collision |
| --- | --- | --- | --- | --- | --- |
| `floor_arrow.glb` | one floor marking of the obstacle's path; repeated ten times; reusable on any floor that needs a route (floors 9-11 have lanes) | 0.50 wide × 0.36 long × 0.004 thick, placed at scale 1 | `paint_lobby_blue` #668db0 (new material, roughness 0.9; floor 2 overrides it, see Finishes) with a thin `ink_outline` #5a3217 edge | a flat, chunky chevron (an open "V" about 0.12 thick per arm) authored with its **tip toward -Z**, slightly rounded corners, like painted floor tape. A flat mesh, not a decal: it needs no texture, matches the cardboard style and shows the same in every light | pivot at the bottom centre; placed at y 0.0085, just above the tile top (0.008), with its top at 0.0125, so it does not z-fight; no collision |

A Godot `Decal` is the alternative (no geometry, follows the floor exactly), but it needs a texture and an albedo setup that the other floors do not use. **Recommendation:** the flat mesh.

### Object scenes (set-dresser)

| Scene | From | Collision |
| --- | --- | --- |
| `guest_monitor.tscn` | `guest_monitor.glb` | none (it sits on the desk). `Text` (the live number, amber) and `Title` ("GUESTS", warm cream) are bold Fredoka `Label3D`s 3 mm in front of the screen, turned -30° about X |
| `badge_reader.tscn` | the existing `badge_reader.glb` (SEC-01; also used on floors 9-10 and 12-13) | one `BoxShape3D` 0.30 × 0.95 × 0.30 centred at y 0.475. No `Text` label (the reader's light states belong to later floors' logic) |
| `floor_arrow.tscn` | `floor_arrow.glb` | none (flat decor) |

### Materials

`counter_white`, `paint_lobby_blue`, `paint_lobby_blue_dark` and `paint_lobby_blue_floor` (see Finishes), as floor-owned overrides. If the environment-artist prefers shared material resources, put them with the other office materials and reference them from the floor scene.

## Decisions and open questions

| Topic | Decision or question |
| --- | --- |
| Two desks as one counter | One desk's ledge (2.19 m in the room) cannot hold a display, a four-badge tray and a form counter. Two `office_desk` instances side by side make one 4.4 m reception counter, which also suits a floor named "Reception Desk". They sit 0.02 m apart (local ±0.74) so the collision boxes do not touch; the seam sits under the guest counter |
| **Staff chair (open question)** | Not placed. The room's only chairs are the three visitor chairs, so a player counting real chairs gets 3, C3's final value, and the teal office chair cannot be mistaken for a fourth. The counter reads as a stand-up reception counter. **Recommendation:** leave it out; if the critic scores R4 under 4, add the `office_chair` behind the counter at local (0, 0, -0.9) only if C3's text makes clear it counts the display, not the room |
| C3 and real chairs | C3 sets a display, not a chair count. Three real chairs agree with the final value, and the display sits at the head of the chair row, so "the display for the chairs" is obvious. No decor is seat-like |
| Badge tray | A `paper_tray` stretched to scale (2, 1, 1) on x holds four badges in a row; there is no collision, so the stretch is safe. Its rim ends thicken slightly. Alternative: a new long tray model. **Recommendation:** keep the stretched tray unless the critic finds the rim odd |
| Badge reader role | The guide makes the reader a floor-2 prop but no challenge step uses it. It stands on the path from the supply to the tray, as the check-in point a badge passes. It stays decor-like (no logic here) |
| Badge supply | five badges: more than any value C2 needs, so the supply never runs out and is never the answer |
| Guest and visitor tokens | **not needed on floor 2.** Guests are a display value (C1), and no step places visitors. Floor 2 does not depend on floor 1's open visitor-sticker decision |
| Displays and captions | One display per variable. The guests use a sign-in monitor titled "GUESTS", because it counts visitors as they arrive (user request, 2026-12-26). The two `numeric_counter`s are each identified by one large flat letter (F, C), the same system as floor 1's tray letters. Starting text stays the scene default "0" |
| Reception board text | "VISITOR\nCHECK-IN" (big, two lines, readable in the zoomed render). **Open question:** "RECEPTION" matches the guide's prop name but repeats the floor board. **Recommendation:** "VISITOR CHECK-IN" |
| Floor arrows | Ten arrows, 0.8 m apart, from the lift to the counter front, with a turn at the centre line. They are part of the obstacle, so they are always visible; the flicker stays on the company sign. In the mock-up they washed out inside the afternoon sun patch; fix round 1 gives them the floor-only `paint_lobby_blue_floor` #3a5672 (see Finishes), which the critic tested as clear blue chevrons. Resolved |
| Props test | Recommend a floor-2 props test like floor 1's: 3 visitor chairs and no other chair, 5 badges on the table and none in the tray, the guest monitor and the 2 counters with captions F, C, the stretched tray empty, the reader at its spot, ten arrows, and no collision box outside the usable area or overlapping another |
| Lighting | `LightingAfternoon` with the floor's cool-white lamps is kept; no change |
| Floor lamp position (fix round 1, optional) | The lamp stands 0.08 m off the rug's front edge (lamp z 2.12 to 2.68, rug to 2.04). Moving it onto the rug's front corner while keeping 0.3 m from chair 3 (which ends at z 1.56) would put its base across the rug's edge, which looks less settled than a lamp standing clear of it. **Decision:** accepted as built; the lamp marks the end of the row, as on floor 1 |
| Desk seam (fix round 1) | The two desks meet under the guest counter with a 0.03 m gap. **Decision:** accepted; the guest monitor covers most of it, and the pair reads as one long counter |
| Paper and seats | No paper or seat-like decor is added in this or later rounds: forms and chairs are both counted on this floor |
| R10 camera distance (open, user) | The user has not yet decided whether R10 is judged at the overview camera or at BLS-72's follow distance. Both floor-2 R10 scores were 3 for the same caption reason, and the critic's renders show the fixed captions reading at 4.5, 11.5 and 21 m, so this fix covers both |
