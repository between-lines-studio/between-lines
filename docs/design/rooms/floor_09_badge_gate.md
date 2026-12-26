# Floor 9: Badge Gate, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_09_badge_gate.tscn` (built: shell, theme, night lighting, emblem, camera and the `Props` groups in Layout; revision 2 below changes `Waiting`, the arrival `Planter` and the GATE `Caption`) |
| Room shell and lighting | `room_shell_security.tscn` (`RoomShellSecurity`, with its `ControlRoom` decor: video wall, site plan, wall panels, six sweeping cameras), `lighting_night.tscn` (`LightingNight`), `PreviewCamera` (keep as is). One lighting override: `LightingNight/Lamps/Lamp03` (the front-left lamp at (-3.1, 2.8, 2.2), over the arrival route) is switched off (`visible = false`). That is the "corridor light is out". No animation, no timer |
| Theme | `features/world/resources/office/themes/floor_09_badge_gate.tres` (walls navy #383f4f, steel-blue checker tiles #727d88 / #626b75, grout #3e454b, trim blue #548cd9) |
| Concept | "The night badge gate": the lift opens into a dim arrival hall where the front light is out and a trail of lit amber arrows leads to the badge check. Three badges wait on a table beside the badge reader. Past the reader a single swing gate is the only gap in a waist-high barrier that crosses the room from wall to wall. Behind it the guard's desk shows the GATE indicator, and the reinforced door the gate protects is set in the back wall. Visitors without a valid badge wait on the bench corner to the right |
| Status | Approved and built; revision 2 (room-critic R4 fix) proposed, for the set-dresser to apply |
| Test | `features/world/tests/unit/objects/test_floor_09_props.gd` (written; it pins the puzzle props, arrows and light but not the `Waiting` group, so revision 2 needs no test change) |

## Story

A night security checkpoint where visitors follow the lit floor arrows from the lift to the badge reader, show one of three badges and see the GATE indicator on the guard's desk say whether the single gate in the barrier opens toward the reinforced door.

**Accent:** the theme trim blue #548cd9 ("information": teal and blue keep their meaning, and it is the shell's own LED and banner colour). It repeats on three pieces in two places: the guard's chair and the two waiting chairs. The barrier's top stripe is the same trim colour, built into the new model rather than added as decor. Amber (#e0b04a, "attention") stays on the obstacle only: the floor arrows and the emergency light.

## Challenge walkthrough

Each step of the floor-9 challenges as the player does it, and the physical spot it uses. This is interior layout only. Showing values, opening the gate and checking results belong to the puzzle code, which is not part of this spec.

| Step | Guide line | Props used | Positions (world) | Starting state |
| --- | --- | --- | --- | --- |
| obstacle | "A corridor light is out. Follow lit floor markers." | `Lamp03` off (see header). `Props/Obstacle/RouteArrow1`-`6` (lit amber arrows) lead out of the lift east along z 0.90, then north on the centre line into the gate lane. `Props/Obstacle/EmergencyLight1` (OBS-04, steady amber) on the `Left00` pilaster marks the left end of the barrier | arrows (-5.00 / -3.75 / -2.50 / -1.25, 0.01, 0.90) tip +X; (0, 0.01, 0.90) and (0, 0.01, -0.35) tip -Z; light (-6.82, 2.00, -1.60) | always in place, arrows and light always lit |
| C1 `badge = 1`, `if badge == 1: gate = 1` | "The guide points to the badge reader. Compare the badge value with the required value. Set the gate when the condition passes" | take `BadgeCheck/BadgeToken1` ("1") from the badge table, present it at `BadgeCheck/BadgeReader` (SEC-01); `GuardDesk/GateIndicator` (UI-02) changes to 1 and `GateLine/Gate` (SEC-02) opens | badge "1" (-2.45, 0.45, -0.75); reader (-1.30, 0, -0.75); indicator (1.50, 1.32, -2.125); gate lane x -0.72 to 0.74 at z -1.50 | three badges on the table; indicator "0"; gate shut |
| C2 invalid badge, gate stays 0 | "Use the invalid badge. Follow the condition, Run, and Check that the gate stays closed" | `BadgeToken0` ("0") at the reader; the indicator stays 0 and the gate stays shut | badge "0" (-2.90, 0.45, -0.75) | as above |
| C3 `badge = 2`, `if badge > 0: gate = 1` | "Compare the badge with zero. Act out the passing condition" | `BadgeToken2` ("2") at the reader; indicator 1, gate opens | badge "2" (-2.00, 0.45, -0.75) | as above |
| C4 `badge = 0`, `if badge > 0` | "Trace the comparison... Explain why the conditional body does not run" | `BadgeToken0` again; indicator stays 0, gate shut | as C2 | as above |

**Counts.** Badge tokens: exactly 3, one per value the challenges use (0, 1, 2), laid out left to right in value order. C2 and C4 both use "0". No other card, tag, token or sign-in sheet is in the room (R7). Badge reader: exactly 1, and no decor reader, keypad or panel anywhere else (the reinforced door has none). Gate indicator: exactly 1 `numeric_counter`, captioned GATE. Gate: one lane (one `gate_section` plus one `gate_end_post`).

## Sources

| Source | What it requires |
| --- | --- |
| `floor-challenge-guide.md`, Floor 9 (lines 459-522) | Objective: open the gate for a valid badge. Concept: conditional tests, comparisons introduced as part of `if`. Props: badge reader, badge tokens, gate indicator. Obstacle: a corridor light is out; follow lit floor markers. C1 `badge == 1` gives gate 1; C2 invalid badge, gate 0; C3 `badge = 2 > 0` gives gate 1; C4 `badge = 0`, gate 0 |
| `floor-asset-guide.md`, floor 9 row | Theme "secure navy and steel". ENV-01 (shell), SEC-01 (badge reader), SEC-02 (modular gate section), PRP-01 (badge tokens), UI-02 (gate indicator), security-door variant. "Geometry variant: security gate and reinforced door. Reuse the reader from Floor 2." C1 valid badge; C2 invalid badge; C3 positive comparison; C4 failed comparison. Obstacle: OBS-04 emergency light |
| `floor-asset-guide.md`, "Object scenes" | Floors place object scenes, never GLBs. `badge_reader.tscn` (panel +Z, collision 0.30 × 0.95 × 0.30), `badge_token.tscn` (flat, clip -Z, empty `Text`), `numeric_counter.tscn` (+Z), `floor_arrow.tscn`, `emergency_light.tscn` (lamps +Z, no collision, floor adds its own `Glow`). `gate_section.tscn`, `gate_end_post.tscn`, `barrier_panel.tscn` and `security_door.tscn` are now built (see Missing models) |
| `floor_06_invoice_corner.md` | The OBS-04 conventions reused here: `emergency_light.tscn` at scale 1 on a pilaster, a floor-owned steady `Glow` (colour #f5a53c, energy 3.0, range 4.0, local (0, 0.15, 0.25)), `floor_arrow` at scale 1 with an `arrow_amber` fill. Also `wood_walnut`, `kraft_walnut` and `board_navy`/`paint_navy` finishes |
| `floor_07_stock_reconciliation.md`, `floor_04_supply_counter.md` | Prop children at scale 1.5, planters and arrows at scale 1; the desk counter anchor for a display; the flat floor-owned `Caption` style for counter and bin captions; `paper_warm` lamp shades |
| `interior-style-guide.md` | R1-R10. Decor kit: rug, low and side tables, floor lamp, planter, paper, cabinets against walls only. Badges are the counted prop, so no paper cards or tags as decor; the only paper decor is two plain paper stacks |

## Room measurements

Measured with `tools/world/measure_room.gd -- 9` and `measure_objects.gd`, and checked against renders of the empty room and of a scratch mock-up of this layout (not in the repository; the barrier and the door were stand-in boxes). Units are metres. +Y is up, -Z is the back wall and +Z is toward the camera.

| Item | Measurement |
| --- | --- |
| Floor | tiles x -7.14 to 7.14, z -5.24 to 4.44. Usable floor between the side wainscots x ±6.88 (the security shell has no heater covers), the back wainscot z -5.05 (pilaster feet to z -5.01) and the open front edge z 4.45: about 13.7 × 9.5 m |
| Lift | left wall, opening z 0.10 to 1.70, jambs to x -6.73, lintel up to y 2.44, indicator y 2.54-2.96. Call plate z 1.95-2.15. It is the only entrance |
| Windows | left rear z -3.50 to -2.70 and left front z 2.80 to 3.60 (bases y 0.10-1.10); right wall z -2.50 to -0.70 and -0.40 to 1.40 (bases y 0.10-0.80); back wall high windows above y 4.36 only. No other doorway: every gap between wall segments is a window or the lift |
| Pilasters | back x ±2.95 to ±3.25 (beside the video wall); left `Left00` z -1.75 to -1.45, face x -6.82. Right wall solid z -5.20 to -2.50 and 1.40 to 4.25 |
| Wall panels (shell) | navy acoustic pads, face x ±6.78, y 1.14-3.90: left z -4.80/-3.69, -2.51/-2.00, -1.21/-0.25, 2.05/2.61 (from y 1.84); right z -4.80/-3.99, -3.20/-2.69, 1.95/4.11 |
| Back-wall decor (shell) | video wall x -2.76 to 2.76, y to about 4.3, front z -4.73; floor board above it; department banner "SECURITY & ACCESS" x -6.20 to -3.80, **y 2.30-2.80**; clock above it; chapter emblem x -5.34 to -4.26, y 4.56-5.64; site plan pinboard and AUTHORIZED PERSONNEL ONLY plaque right of the video wall; company sign x 3.51-6.33, y 4.71-5.29 |
| Cameras (shell) | six CCTV heads at y 5.0, back corners, back pilasters and front side-wall corners; all above every piece in this plan |
| Lamps | `LightingNight/Lamps`: `Lamp00` (0, 3.2, -2.9), `Lamp01` (-4.2, 3.0, -2.6), `Lamp02` (4.2, 3.0, -2.6), `Lamp03` (-3.1, 2.8, 2.2) switched off here, `Lamp04` (3.1, 2.8, 2.2) |
| Camera | `PreviewCamera` at (0, 18.99, 9.90), pitched 60° down, looking at the room centre. The centre line x 0 runs from the camera through the gate lane to the video wall and floor board |

### Sight lines

The camera looks down at 60°, so a point h metres high that is d metres behind a piece of height H is hidden only if h < H - 1.73 d. Checks that matter:

- **Barrier (1.10 m) in front of the guard desk:** the desk front is 0.33 m behind it, so only the lowest 0.53 m of the desk front is hidden. The desk top (0.93) and the GATE indicator (base y 1.32) are in full view, as the mock-up render shows.
- **Gate in front of the video wall:** nothing taller than the 0.004 m arrows stands between the camera and the gate lane. Both floor lamps stand outside the video wall's ends (x ±2.82 to ±3.38) and do not cover the floor board, banner, clock or emblem.
- **Reinforced door (to y 2.20) under the banner (from y 2.30):** 0.10 m clear, so the banner text stays readable.

### Object sizes

Native sizes (width × height × depth) from `measure_objects.gd`; "in room" is at the placed scale.

| Model | Native | Scale | In room | Notes |
| --- | --- | --- | --- | --- |
| `gate_section` | 1.20 × 0.89 × 0.38 | 1.5 | 1.80 × 1.34 × 0.57 | post at local x -0.71 to -0.48 (centre -0.595); arm hinged at local x -0.51, tip at +0.49, y 0.33-0.69; `next_section_anchor` at +1.20 |
| `gate_end_post` | 0.22 × 0.89 × 0.38 | 1.5 | 0.33 × 1.34 × 0.57 | sits where the next section's post would be: local +0.60 native (+0.90 in room) |
| `badge_reader` | 0.30 × 0.95 × 0.30 | 1.5 | 0.44 × 1.43 × 0.44 | panel +Z |
| `badge_token` | 0.13 × 0.02 × 0.20 | 1.5 | 0.20 × 0.03 × 0.30 | flat, clip -Z, label anchor (0, 0.013, 0.065) |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 1.5 | 0.86 × 0.56 × 0.32 | on the desk counter anchor (0, 0.882, 0.25) native |
| `office_desk` | 1.46 × 0.90 × 0.74 | 1.5 | 2.19 × 1.35 × 1.11 | z -0.33 to 0.41 native, ledge +Z, top anchor (0, 0.62, -0.05) |
| `office_chair` | 0.57 × 0.80 × 0.52 | 1.5 | 0.86 × 1.21 × 0.78 | |
| `low_table` | 0.92 × 0.32 × 0.52 | 1.5 | 1.38 × 0.47 × 0.78 | top y 0.45 |
| `side_table` | 0.42 × 0.42 × 0.42 | 1.5 | 0.62 × 0.62 × 0.62 | |
| `visitor_chair` | 0.48 × 0.79 × 0.50 | 1.5 | 0.72 × 1.18 × 0.75 | front +Z |
| `filing_cabinet` | 0.50 × 1.12 × 0.57 | 1.5 | 0.75 × 1.68 × 0.85 | drawers +Z, z -0.27 to 0.30 native |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 1.5 | 0.56 × 2.12 × 0.56 | |
| `rug` | 2.72 × 0.03 × 1.82 | (1.0, 1.5, 1.5) | 2.72 × 0.04 × 2.72 | flat, no collision; X kept at 1.0 so the rug fits the waiting group (revision 2) |
| `floor_planter` | 0.69 × 1.35 × 0.69 | 1 (arrival planter 1.25) | 0.69 × 1.35 × 0.69 (0.86 × 1.69 × 0.86) | |
| `paper_stack` | 0.23 × 0.05 × 0.19 | 1.5 | 0.35 × 0.08 × 0.29 | |
| `floor_arrow` | 0.50 × 0.004 × 0.36 | 1 | same | tip -Z at 0°; -90° points +X |
| `emergency_light` | 0.37 × 0.31 × 0.13 | 1 | same | back at z 0 |
| `barrier_panel` (new) | 1.90 × 1.10 × 0.12 | 1 | same | see Missing models |
| `security_door` (new) | 1.20 × 2.20 × 0.15 | 1 | same | see Missing models |

## Top-down plan

One character is 0.25 m. Character i is centred on x = -7.0 + 0.25 i, so the centre line x 0 falls on a character, and each row's z is printed on the right. The back wall is at the top and the camera side at the bottom. `|` on the left edge is the lift opening. `:` outlines the four zones (snapped to the 0.25 m grid; real gaps are under "Routes and clearances"). The plan was rasterised by a script from the footprints in the Layout table, so it is to scale. The barrier row z -1.50 is the boundary between zone 3 (above) and zones 1 and 2 (below).

```
#:::::RRRRR::::::VVVVVVVVVVVVVVVVVVVVVVV::::::::::::::::#  z -5.00
#:PPP          LLVVVVVVVVVVVVVVVVVVVVVVVLL          KKK:#  z -4.75
#:PPP          LL                       LL          KKK:#  z -4.50
#:PPP                                               KKK:#  z -4.25
#:                                                     :#  z -4.00
#:                                 hhh              KKK:#  z -3.75
#:                                 hhh              KKK:#  z -3.50
#:                                 hhh              KKK:#  z -3.25
#:                              DDDDDDDDD              :#  z -3.00
#:                              DDDDDDDDD              :#  z -2.75
#:                              DDDDDDDDD              :#  z -2.50
#:                              DnnnDDDDD              :#  z -2.25
#:                              DnnnDDDDD              :#  z -2.00
#E                      GG     GG                      :#  z -1.75
#E----------------------GGaaaaaGG-----------------------#  z -1.50
#          :            GG     GG:                      #  z -1.25
#          :PPP TTTTT            :                      #  z -1.00
#          :PPP bTbTb rr         :                      #  z -0.75
#          :PPP TTTTT            :                      #  z -0.50
#          :                ^    :                      #  z -0.25
#          :::::::::::::::::::::::                      #  z  0.00
|======::::::::::::::::::::::::::                       #  z  0.25
|======                         :          :::::::::::::#  z  0.50
|======                         :          :         LLL#  z  0.75
|====== >    >    >    >    ^   :          :         LLL#  z  1.00
|======                         :          :~~~~~~~~~~~:#  z  1.25
|======                         :          :~~~~~~~~~~~:#  z  1.50
#:                              :          :~~~~~~~ccc~:#  z  1.75
#:                              :          :~~ttt~~ccc~:#  z  2.00
#:                              :          :~~ttt~~ccc~:#  z  2.25
#:                              :          :~~ttt~~sss~:#  z  2.50
#:                              :          :~~ttt~~sss~:#  z  2.75
#PPPP                           :          :~~ttt~~ccc~:#  z  3.00
#PPPP                           :          :~~ttt~~ccc~:#  z  3.25
#PPPP                           :          :~~~~~~~ccc~:#  z  3.50
#:                              :          :~~~~~~~~~~~:#  z  3.75
#:                              :          :           :#  z  4.00
#:                              :          :           :#  z  4.25
```

| Key | Piece | Key | Piece |
| --- | --- | --- | --- |
| `=` | lift landing, kept clear | `V` | video wall (shell) |
| `>` `^` | lit amber floor arrows (obstacle route) | `E` | emergency light on the `Left00` pilaster (OBS-04) |
| `G` | gate posts: `gate_section` post and `gate_end_post` (SEC-02) | `a` | gate arm, the lane x -0.72 to 0.74 |
| `-` | barrier panels (new decor), wall to gate on both sides | `r` | badge reader (SEC-01) |
| `T` | badge table (`low_table`) | `b` | badge tokens 0, 1, 2 (PRP-01) |
| `D` | guard desk (`office_desk`) | `n` | GATE indicator on the desk ledge (UI-02) |
| `h` | guard chair (accent) | `R` | reinforced door on the back wall (new decor) |
| `K` | filing cabinets against the right wall | `L` | floor lamps |
| `P` | planters | `~` | slate rug |
| `c` | waiting chairs (accent) | `s` `t` | side table, low table with a paper stack |

## Zones

| Zone | Job | Anchor | Contents | Area |
| --- | --- | --- | --- | --- |
| 1 Arrival and lit route | where the player steps out of the lift into the dim hall and picks up the obstacle's arrow trail; the light that is out hangs over it | the lift and the amber arrow trail | lift landing (kept clear), arrows 1-5, front-left planter by the window | x -6.88 to 1.00, z 0.25 to 4.45 |
| 2 Badge check | the public half of the focal station: choose a badge, present it, walk into the lane | the badge table and reader, square to the gate | badge table with three badges, badge reader beside the lane, planter at the table's west end, arrow 6 at the lane mouth | x -4.25 to 1.25, z -1.44 to 0.00 |
| 3 Secure side | the gate line (focal point, on the centre line) and what it protects: the guard's desk shows the gate state, the reinforced door is where a valid badge leads | the gate and barrier line, with the reinforced door in the back wall | gate section and end post, six barrier panels, emergency light, guard desk with GATE indicator, paper stack and chair, reinforced door with a corner planter, two floor lamps framing the video wall, two filing cabinets on the right wall | x -6.88 to 6.88, z -5.07 to -1.44 |
| 4 Waiting | where a visitor without a valid badge sits; tells the room's story from the camera | the slate rug | rug, two accent waiting chairs facing the gate, side table between them, low table with a paper stack, floor lamp | x 3.75 to 6.88, z 0.50 to 4.45 |

## Layout

Every group is a `Node3D` under `Props`, at **scale 1** and unturned, so a child's local offset equals its world offset from the group origin. Children carry their own scale (1.5 for prop models, except the rug at (1.0, 1.5, 1.5); 1 for planters, except the arrival planter at 1.25; arrows, the emergency light and the two new models). Turns are about Y, and +Z faces the camera; a positive turn is anticlockwise seen from above (90° turns +Z toward +X).

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local | World and footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `GateLine` (0, 0, -1.50) | `Gate` | `gate_section.tscn` (new scene, see Missing models), scale 1.5 | SEC-02 | the single gate, centred on the room's centre line; the focal point | (0, 0, 0) | post x -1.06 to -0.72, arm x -0.77 to 0.74; z -1.78 to -1.22 | 0° | arm along +X, label anchors ±Z | yes (post always; arm only while shut) |
| | `GateEnd` | `gate_end_post.tscn` (new scene), scale 1.5 | SEC-02 | the arm's catch post | (0.90, 0, 0) | x 0.74 to 1.06; z -1.78 to -1.22. Lane between posts 1.46 m | 0° | - | yes |
| | `BarrierL1`-`L3` | `barrier_panel.tscn` (new), scale 1 | decor | closes the line from the gate post to the left wall | (-2.015, 0, 0), (-3.915, 0, 0), (-5.815, 0, 0) (as built) | x -2.965 to -1.065, -4.865 to -2.965, -6.765 to -4.865; z -1.56 to -1.44. Touches the gate post (x -1.065) and sits 5 mm into the `Left00` pilaster foot (a 0.26 m tall block, face x -6.76). **The one exception to the 0.05 m grid:** three 1.90 m panels need 5.70 m and only 5.695 m is free between foot and post. Every on-grid set clips a solid: -2.05 / -3.95 / -5.85 puts L3 0.04 into the foot, -2.00 / -3.90 / -5.80 puts L1 0.015 into the gate post. Both fail `test_floor_09_props.gd` (foot tolerance 6 mm), and either clip would show. The 3.5 cm offset is invisible in both renders | 0° | trim stripe on both faces | yes |
| | `BarrierR1`-`R3` | as above | decor | closes the line from the end post to the right wall | (2.05, 0, 0), (3.95, 0, 0), (5.85, 0, 0) | x 1.10 to 3.00, 3.00 to 4.90, 4.90 to 6.80; z -1.56 to -1.44. 0.04 from the end post, 0.08 from the right window base | 0° | as above | yes |
| `BadgeCheck` (-2.45, 0, -0.75) | `BadgeTable` | `low_table.tscn`, scale 1.5, walnut | decor | the badge supply, square to the barrier | (0, 0, 0) | x -3.14 to -1.76, z -1.14 to -0.36, top y 0.45; 0.30 in front of the barrier | 0° | long side along X | yes |
| | `BadgeToken0`, `BadgeToken1`, `BadgeToken2` | `badge_token.tscn`, scale 1.5, `Text` "0", "1", "2", plus floor-owned flat `Caption` "0", "1", "2" on the table top in front of each card | PRP-01 | the three badges C1-C4 use, in value order | (-0.45, 0.45, 0), (0, 0.45, 0), (0.45, 0.45, 0) | x -2.90, -2.45, -2.00; y 0.45; z -0.75; 0.25 apart edge to edge | 0° | up, clip -Z | no |
| | `BadgeReader` | `badge_reader.tscn`, scale 1.5, steel body | SEC-01 | where each badge is presented; at the lane mouth, left of the gate post | (1.15, 0, 0) | (-1.30, 0, -0.75); x -1.52 to -1.08, z -0.97 to -0.53; 0.24 from the table, 0.47 in front of the barrier, its east face 0.02 west of the gate post's outer face so the lane mouth stays open | 0° | panel +Z | yes |
| | `Planter` | `floor_planter.tscn`, scale 1 | decor | closes the station's west end (R4) | (-1.30, 0, 0) | (-3.75, 0, -0.75); x -4.10 to -3.40, z -1.10 to -0.40; 0.26 from the table | 0° | - | yes |
| `GuardDesk` (2.05, 0, -2.50) | `Desk` | `office_desk.tscn`, scale 1.5, walnut top, steel body | decor | the guard's desk, ledge toward the lane, behind the right barrier | (0, 0, 0) | x 0.96 to 3.14, z -3.00 to -1.89; 0.33 behind the barrier, 0.22 east of the arm's swing arc | 0° | ledge +Z | yes |
| | `GateIndicator` | `numeric_counter.tscn`, scale 1.5, `Text` "0", floor-owned flat `Caption` "GATE" (`pixel_size` **0.0026**, was 0.0018 in the build; font 48, outline 10 unchanged, about 0.45 m wide on the 0.86 m counter) | UI-02 | shows gate 0 or 1 for C1-C4 | (-0.55, 1.32, 0.375) | (1.50, 1.32, -2.125); x 1.07 to 1.93; base 0.22 above the barrier top, beside the lane | 0° | +Z | no |
| | `Papers` | `paper_stack.tscn`, scale 1.5 | decor | the guard's log | (0.55, 0.93, -0.075) | (2.60, 0.93, -2.575) | 0° | - | no |
| | `Chair` | `office_chair.tscn`, scale 1.5, accent cloth | decor | the guard's seat (accent 1) | (0, 0, -1.00) | x 1.62 to 2.48, z -3.92 to -3.14, tucked under the desk's knee space | 0° | toward the desk | yes |
| `SecureSide` (0, 0, 0) | `SecurityDoor` | `security_door.tscn` (new), scale 1 | decor (security-door variant) | the reinforced door the gate protects, centred under the banner | (-5.00, 0, -5.07) | x -5.60 to -4.40, y 0 to 2.20, protrudes to z -4.92 | 0° | +Z | yes |
| | `DoorPlanter` | `floor_planter.tscn`, scale 1 | decor | softens the back-left corner beside the door | (-6.35, 0, -4.55) | x -6.70 to -6.00, z -4.90 to -4.20; 0.08 from the left pads, 0.40 from the door | 0° | - | yes |
| | `LampLeft`, `LampRight` | `floor_lamp.tscn`, scale 1.5, `paper_warm` shades | decor | frame the video wall and floor board symmetrically (R2) | (-3.10, 0, -4.65), (3.10, 0, -4.65) | x ∓3.38 to ∓2.82, z -4.93 to -4.37; 0.08 in front of the back pilasters | 0° | - | yes |
| | `Cabinet1`, `Cabinet2` | `filing_cabinet.tscn`, scale 1.5, steel paint | STO-01 kit decor | records storage behind the line; tall weight for the right side | (6.30, 0, -4.40), (6.30, 0, -3.60) | x 5.85 to 6.70; z -4.77 to -4.03 and -3.97 to -3.23; 0.08 from the right pads | -90° | drawers -X | yes |
| `Waiting` (5.40, 0, 2.60) | `Rug` | `rug.tscn`, **scale (1.0, 1.5, 1.5)**, slate | decor | the waiting zone's anchor; group origin is its centre | (0, 0, 0) | 2.72 × 2.72 m: x 4.04 to 6.76, z 1.24 to 3.96; 0.37 of rug beyond the low table, 0.35 beyond the chair backs | 0° | - | no |
| | `Chair1`, `Chair2` | `visitor_chair.tscn`, scale 1.5, accent cloth | decor | visitors waiting, facing the gate side (accents 2 and 3) | (0.60, 0, -0.70), (0.60, 0, 0.70) | (6.00, 0, 1.90), (6.00, 0, 3.30); x 5.66 to 6.41; z 1.54 to 2.26 and 2.94 to 3.66 | -90° | -X | yes |
| | `SideTable` | `side_table.tscn`, scale 1.5, steel accent | decor | between the chairs | (0.65, 0, 0) | (6.05, 0, 2.60); x 5.74 to 6.36, z 2.29 to 2.91 | 0° | - | yes |
| | `LowTable` | `low_table.tscn`, scale 1.5, walnut | decor | in front of the chairs, mirrored with them about the rug's centre x 5.40 | (-0.60, 0, 0) | (4.80, 0, 2.60); x 4.41 to 5.19, z 1.91 to 3.29; 0.47 leg room to the chair fronts | 90° | long side along Z | yes |
| | `Papers` | `paper_stack.tscn`, scale 1.5 | decor | visitor leaflets | (-0.60, 0.45, 0) | (4.80, 0.45, 2.60) | 90° | - | no |
| | `Lamp` | `floor_lamp.tscn`, scale 1.5, `paper_warm` shade | decor | marks the zone's back corner | (1.10, 0, -1.65) | (6.50, 0, 0.95) (world unchanged); x 6.22 to 6.78, z 0.67 to 1.23; 0.10 from the right window base | 0° | - | yes |
| `Arrival` (0, 0, 0) | `Planter` | `floor_planter.tscn`, scale 1 | decor | the arrival hall's one piece, in front of the left front window; **scale 1.25** so it differs from the two scale-1 planters on the same wall (R6) | (-6.35, 0, 3.25) | x -6.79 to -5.91, z 2.81 to 3.69; 0.09 from the wainscot, 0.76 from the front edge | 0° | - | yes |
| `Obstacle` (0, 0, 0) | `RouteArrow1`-`4` | `floor_arrow.tscn`, scale 1, lit `arrow_amber` | decor (obstacle markers) | the lit trail east from the lift | (-5.00 / -3.75 / -2.50 / -1.25, 0.01, 0.90) | z 0.65 to 1.15; the first 1.70 m from the lift doors | -90° | tip +X | no |
| | `RouteArrow5`, `RouteArrow6` | as above | decor (obstacle markers) | the turn north on the centre line into the gate lane | (0, 0.01, 0.90), (0, 0.01, -0.35) | x -0.25 to 0.25; the last tip 0.69 short of the gate posts | 0° | tip -Z | no |
| | `EmergencyLight1` | `emergency_light.tscn`, scale 1, plus a floor-owned `Glow` | OBS-04 | the steady amber light at the barrier's wall end, lighting the first arrows and the badge table | (-6.82, 2.00, -1.60) | on the `Left00` pilaster face, protrudes to x -6.69 | 90° | +X | no |

`Glow` is an `OmniLight3D` child of `EmergencyLight1` at local (0, 0.15, 0.25), exactly as floor 6: colour Color(0.96, 0.65, 0.24) #f5a53c, energy 3.0, range 4.0, no shadow, steady. The floor adds only this one fixture. The arrows read as "lit markers" through their emissive fill (Finishes), so they stay visible past the glow's reach.

Names the props test should find:

- `Props/GateLine/Gate`, `GateEnd`, `BarrierL1`-`L3`, `BarrierR1`-`R3`
- `Props/BadgeCheck/BadgeTable`, `BadgeToken0`-`2`, `BadgeReader`, `Planter`
- `Props/GuardDesk/Desk`, `GateIndicator`, `Papers`, `Chair`
- `Props/SecureSide/SecurityDoor`, `DoorPlanter`, `LampLeft`, `LampRight`, `Cabinet1`, `Cabinet2`
- `Props/Waiting/Rug`, `Chair1`, `Chair2`, `SideTable`, `LowTable`, `Papers`, `Lamp`
- `Props/Arrival/Planter`
- `Props/Obstacle/RouteArrow1`-`6`, `EmergencyLight1` (with `Glow`)

### Finishes

Floor-owned materials, set as surface overrides on this floor's instances only (the shared scenes stay unchanged).

| Material | Colour | Used on (surface replaced) |
| --- | --- | --- |
| `paint_steel` | Color(0.56, 0.60, 0.64) #8f99a3 | `Gate`, `GateEnd`, `BadgeReader`, `Desk` (`kraft_body`); `SideTable` (`paint_sage_accent`); `Cabinet1`-`2` (`paint_sage`) |
| `paint_steel_dark` | Color(0.42, 0.46, 0.50) #6b757f | `Cabinet1`-`2` (`paint_sage_dark`) |
| `paint_navy` | floor 6's `paint_navy` value | `Gate`, `GateEnd` (`wood_warm`), so the posts read navy and steel with their brass trim |
| `wood_walnut`, `kraft_walnut` | floor 6's values, Color(0.42, 0.275, 0.188) and Color(0.478, 0.337, 0.22) | `Desk` (`wood_warm`); `BadgeTable`, `LowTable` (`wood_warm`, `kraft_body`) |
| `cloth_accent` | Color(0.329, 0.549, 0.851) #548cd9, the theme trim | `GuardDesk/Chair` (`cloth_teal`); `Waiting/Chair1`-`2` (`cloth_terracotta`). Accent count 3 pieces in 2 zones |
| `cloth_slate` | Color(0.298, 0.325, 0.361) #4c535c | `Rug` (`cloth_sage`) |
| `paper_warm` | shared | lamp shades (`cloth_sage`), as on floor 4 |
| `arrow_amber_lit` | albedo Color(0.878, 0.69, 0.29) #e0b04a, emission the same colour, energy 1.5 | `RouteArrow1`-`6` fill (`paint_lobby_blue`). Yellow means attention |

The badge reader keeps its `cloth_teal` panel and its `status_light`; the reader's light states belong to the puzzle code. The `GateIndicator` `Text` keeps the shared yellow digit; its flat `Caption` "GATE" and the badge captions use floor 4's ink caption style.

### Routes and clearances

| Route | Width |
| --- | --- |
| Lift out | the landing x -6.88 to -5.40 is clear; the arrival hall is open from the badge table's front (z -0.36) to the front edge (4.45) and from the front planter (x -5.91) to the rug (4.04): about 9.9 × 4.8 m |
| Arrival to the gate | along the arrows on z 0.90, then north on x 0 into the lane: open floor 1.5 m or more on every side |
| Gate lane | 1.46 m between the posts (x -0.72 to 0.74). The lane mouth is clear from the reader's east face (x -1.08) eastward |
| Secure side | the whole strip z -5.07 to -1.56 is open except the desk, chair, lamps, cabinets, door planter. From the lane to the door: 4 m or more clear. The arm's swing, if it swings, sweeps a 1.5 m arc on the -Z side (x -0.77 to 0.74, z -3.00 to -1.50); nothing stands in it |
| Arrival to waiting | open floor x 1.06 to 4.04 between the gate's end post line and the rug, and all of z 0.00 to 1.24 |
| No bypass | the barrier runs unbroken from x -6.80 to 6.80 apart from the lane; the right wall-end gap is 0.08 m and the left end touches the `Left00` pilaster foot, too narrow to pass |
| Gaps within groups | barrier panels touch each other and sit 0.04 from the gate posts; badge table to reader 0.24, to planter 0.26; desk to chair 0.14 (tucked); cabinets 0.06 apart; waiting chairs 0.03 from the side table |
| Gaps between groups | badge table and planter to the barrier 0.30 and 0.34 (the barrier stands in for a wall); desk to barrier 0.33; everything else 0.4 m or more |
| Clear floor | about 14 m² of the 130 m² floor is furniture or rug; well over a third stays clear |

The layout's footprints were checked pairwise by a script: there are no overlaps apart from one intentional exception: `BarrierL3` sits 5 mm into the `Left00` foot, which the props test allows. The only gaps under 0.4 m are the ones listed above.

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four zones, each with one job and anchor: arrival (lift and arrow trail), badge check (table and reader), secure side (gate line and reinforced door), waiting (rug). The barrier draws the main division in plain view | 5 |
| R2 Focal point | The gate lane sits on the centre line under the video wall and floor board, framed by the symmetric barrier halves and the two floor lamps. Nothing tall stands between it and the camera | 5 |
| R3 Alignment | Every piece is square to the walls on a 0.05 m grid (one exception: `BarrierL1`-`L3` sit 0.035 m off grid because the panels exactly fill the gap; see their row), turned 0°, 90° or -90°. The barrier, gate, badge table and reader share the z -1.50 / -0.75 lines; the lamps mirror on x ±3.10. The waiting group shares one axis: rug centre, group origin x 5.40, low table (4.80) and chairs (6.00) mirrored ±0.60 about it, all on z 2.60 | 5 |
| R4 Groupings | Badge table plus badges, reader and planter; gate plus barrier and indicator desk; desk plus chair and papers; door plus planter; waiting rug plus chairs, side and low tables, paper and lamp. Revision 2 sizes the rug to the group (2.72 m square, 0.35-0.37 m margin past the furniture, inside the kit's 0.3-0.5 m), so it no longer reads as an empty mat with furniture pushed to the wall | 4 |
| R5 Clearance | Lane 1.46 m; every route 1.5 m or more; groups 0.4 m apart except the barrier-adjacent 0.30-0.34 m listed (the barrier acts as a wall, where 0.3 is the rule); leg room 0.47 m | 4 |
| R6 Balance | Tall pieces spread: door and planter back-left, cabinets back-right, lamps either side of the video wall, mid-left planter, front-left planter (scale 1.25, so the three left-wall planters are not identical), front-right lamp. The heavier waiting group front-right balances the badge station mid-left | 4 |
| R7 Restraint | Small decor: arrival 1 (planter; deliberately sparse so the dark route reads), badge check 1 (planter), secure side 4 (papers, door planter, two lamps), waiting 3 (papers, side table, lamp). About 89 % of the floor is clear. No decor looks like a badge, a reader or a counter | 4 |
| R8 Palette | Navy, steel and walnut with brass trim, inside "secure navy and steel". The trim blue repeats on three seats in two zones; amber appears only on the obstacle | 5 |
| R9 Storytelling | From the render: a night checkpoint, a dark arrival hall with a lit trail, a badge table at a gate in a barrier, a guard's desk and a reinforced door behind it, a waiting corner for the turned-away | 5 |
| R10 Readability | Indicator, reader panel and badges face +Z; all in clear view over the barrier or in front of it. The floor board, banner, clock and emblem stay visible. In the 3200 × 1800 mock-up the "0" on the indicator reads but the badge `Text` did not, so this spec adds a flat caption under each badge (see Decisions) | 4 |

## Missing models

### GLBs without an object scene (all built since; kept for reference)

| Scene | Owner | Brief |
| --- | --- | --- |
| `gate_section.tscn` | `interactables-artist` (the gate opens from puzzle code) | `Model` (`gate_section.glb`), plus `Body` with **two** collision shapes, not the usual single box: `PostCollision` around the post (0.23 × 0.89 × 0.38 native at local x -0.595) that is always on, and `ArmCollision` around the arm (1.00 × 0.36 × 0.06 at local x -0.01, y 0.51) that the puzzle code disables while the gate is open. One box round the whole mesh would block the lane even when open. Keep the arm a separate node pivoting at its hinge (local x -0.51) so code can swing it; on this floor it must open toward -Z (a +Z swing would hit the reader). Optional `Text` at `gate_section_label_front_anchor`, empty in the shared scene. Add it to `objects.txt` and to the asset guide's "Object scenes" table (SEC-02, arm along +X) |
| `gate_end_post.tscn` | `interactables-artist` (same family) | `Model` (`gate_end_post.glb`) plus `Body/Collision` with one box 0.22 × 0.89 × 0.38 at y 0.445. No `Text`. Add it to `objects.txt` and the "Object scenes" table |

### New models (both built since; kept for reference)

| Model | Owner | Brief |
| --- | --- | --- |
| `barrier_panel.glb` (+ `barrier_panel.tscn`) | `environment-artist` (decor) | **Purpose:** closes the gate line from the gate posts to the walls so the gate is the only way through (R9, and the challenge's "open the gate" means something). Reusable as floor 10's lane divider. **Size:** built at scale 1, 1.90 m long (X) × 1.10 m tall × 0.12 m deep, origin at the base centre, chainable end to end (`next_panel_anchor` at +1.90). **Materials:** steel-painted frame and two slim end posts in the gate posts' style (rounded caps, brass bolt heads, ink outline), a navy board infill (`board_navy`), a 0.06 m theme-trim stripe along the top rail on both faces (`Office_ThemeTrim` so it follows the floor theme). **Silhouette:** low, flat and calm; a straight top rail, no glazing, no signage, no reader or keypad. Scene: `Model` plus `Body/Collision` one box around the mesh |
| `security_door.glb` (+ `security_door.tscn`) | `environment-artist` (decor, non-interactive) | **Purpose:** the asset row's "security-door variant / reinforced door": what the gate protects. **Size:** 1.20 m wide × 2.20 m tall including the frame (it must stay under the banner's lower edge at y 2.30) × 0.15 m deep from the wall face, origin at the bottom centre of the back face, facing +Z. **Materials:** steel leaf (`paint_steel` tone) with a heavy steel frame, a brushed kick plate, a narrow wired-glass vision panel (dark glass with a cream wire grid), a brass push bar, and a theme-trim band across the leaf. **Silhouette:** clearly heavier than ENV-02 (thicker frame, rivet rows, exposed hinges on the left). **No** card reader, keypad or handle light next to it, because the room's one reader is a counted prop. Scene: `Model` plus `Body/Collision` |

## Decisions and open questions

| Question | Decision or recommendation |
| --- | --- |
| The room has no corridor; where is the "corridor light"? | The arrival hall from the lift to the gate acts as the corridor. Switching off `Lamp03` (the lamp over it) is the "light out"; the arrows are the "lit floor markers". It is a static override, with no flicker or timer. **Recommend** the set-dresser sets `visible = false` on `LightingNight/Lamps/Lamp03` in the floor scene (not in `lighting_night.tscn`, which other floors share) |
| "Gate indicator" has no dedicated model | Use the shared UI-02 `numeric_counter` showing 0 or 1, captioned GATE, as floors use for every value display. It sits on the guard desk ledge right beside the lane, not on the gate (the gate posts have no display anchor). If a later floor wants a light on the gate itself, that is a gate-scene change for the `interactables-artist` |
| Badge labels did not read in the mock-up | The shared `badge_token` `Text` is too small at this camera distance. **Recommend** a floor-owned flat `Caption` ("0", "1", "2") on the table top in front of each card, in floor 4's ink caption style, rather than enlarging the shared scene's text. Verify in the built room's camera render |
| Which badge is "invalid" in C2? | The guide gives no value. The layout offers "0" (it fails both `== 1` and `> 0`, and C4 uses it again). **Recommend** the puzzle code uses badge 0 for C2 |
| A gate needs something to gate | The barrier closes the room wall to wall. Built: `barrier_panel.glb` and `barrier_panel.tscn` (1.90 × 1.10 × 0.12 m, `next_panel_anchor` at +1.90), placed as `BarrierL1`-`L3` and `R1`-`R3` |
| Reinforced door | Built: `security_door.glb` and `security_door.tscn`, set under the banner on the back-left wall. Its vision panel is being reworked by the `environment-artist` so it does not read as a keypad (the room's only reader must be the badge reader); re-render after that lands |
| Badge reader finish | Its `kraft_body` gets steel on this floor so it matches the gate. The shared scene is unchanged |
| Revision 2 (room-critic R4 = 3) | The waiting rug ran x 2.56-6.64 with the furniture from x 4.51, leaving 1.95 m of bare rug on the west. Took option (a): rug narrowed and the group re-centred on it. Set-dresser changes in `floor_09_badge_gate.tscn`, build value then new value: `Props/Waiting` origin (4.6, 0, 2.6) to **(5.40, 0, 2.60)**; `Rug` scale 1.5 uniform to **(1.0, 1.5, 1.5)** at local (0, 0, 0); `Chair1` local (1.5, 0, -0.7) to **(0.60, 0, -0.70)**, `Chair2` (1.5, 0, 0.7) to **(0.60, 0, 0.70)** (turn -90° unchanged); `SideTable` (1.55, 0, 0) to **(0.65, 0, 0)**; `LowTable` (0.3, 0, 0) to **(-0.60, 0, 0)** (on the rug's z 2.60 axis and mirrored with the chairs about x 5.40 rather than at x 5.40 itself: a table centred at 5.40 ends at x 5.79, and with 0.47 m leg room the chairs would reach x 7.01, past the 6.88 wainscot); `Papers` (0.3, 0.45, 0) to **(-0.60, 0.45, 0)**; `Lamp` (1.9, 0, -1.65) to **(1.10, 0, -1.65)** (world (6.50, 0, 0.95) unchanged). The rug's non-uniform scale makes its side borders a little thinner than its front and back borders in the top view; accepted. Optional items taken: `Props/GuardDesk/GateIndicator/Caption` `pixel_size` 0.0018 to **0.0026**; declined: barrier grid (keep -2.015 / -3.915 / -5.815; see the `BarrierL1`-`L3` row); `Props/Arrival/Planter` (-6.40, 0, 3.20) scale 1 to **(-6.35, 0, 3.25) scale 1.25**. Counts unchanged; the arrow route on z 0.90 ends at x 0.25, 3.8 m short of the rug |
| Index | `objects.txt` and the asset guide's "Object scenes" table need the four new scenes. That is the set-dresser's and artists' job, not this spec's |
