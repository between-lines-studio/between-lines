# Floor 10: Two-Lane Entry, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_10_two_lane_entry.tscn` (built: shell, theme, wall signs, emblem, lighting, camera and the `Props` node with all the groups in Layout) |
| Room shell and lighting | `room_shell_security.tscn` (`RoomShellSecurity`), `lighting_cloudy.tscn` (`LightingCloudy`), `PreviewCamera`. Keep all three as they are |
| Player | `operations_manager.tscn`, node `OperationsManager` at the floor root, at (-6.2, 0, 0.5) on the lift landing. Floor 1's settings: scale 1.34, `walk_speed` 1.85, `walk_animation_speed` 2.45, `collide_with_world` on |
| Theme | `features/world/resources/office/themes/floor_10_two_lane_entry.tres` (walls #3c3e43, tiles #818b88 / #6f7875, grout #474c4b, trim amber #d59e4b) |
| Concept | `else` |
| Status | Approved and built (2026-12-26). Changed the same day by user request or approval: walk-through scanner gates with IF and ELSE on their headers, player collision on, and a longer `Divider`. One problem is still undecided (see Open problems) |
| Test | `features/world/tests/unit/objects/test_floor_10_props.gd` (exists; see Props test) |

## Story

A daytime visitor checkpoint where every badge is sent somewhere: badge 1 goes through the light lane to the secure door, and anyone else goes through the dark lane to the guard's desk.

**Accent:** the theme trim amber #d59e4b, on the visitor chairs and on the barrier and door trim. It also matches the shell's trim and banner.

**Its own room beside floor 9:** the same shell and barriers, but cloudy daylight instead of night, two matching walk-through scanner gates instead of one swing gate, light and dark numbered runners, and a divided secure side.

## Challenge walkthrough

This is interior layout only. Showing values, opening an arm and checking results belong to the puzzle code, which is not part of this spec.

Starting state for every step: both arms shut, both gates' lights red and both header screens at 0 (`gate = 0`). The player takes a badge from the table, presents it at the reader and presses Run.

| Step | Badge | Expected | Props used | Result in the room |
| --- | --- | --- | --- | --- |
| C1 Guided | 1 | gate 1 | `BadgeToken1`, `BadgeReader`, `ScannerGate1` | Lane 1's arm opens, its lights turn green and its sign shows 1 |
| C2 Act | 0 | gate 2 | `BadgeToken0`, `BadgeReader`, `ScannerGate2` | Lane 2's arm opens, its lights turn green and its sign shows 2 |
| C3 Act | 2 | gate 2 | `BadgeToken2`, `BadgeReader`, `ScannerGate2` | Same as C2, through the same `else` |
| C4 Explain | 1 | gate 1 | as C1, plus both `LaneWord` labels | Lane 1's arm opens; the IF and ELSE words on the gates and unused lane 2 support the explanation |

**Counts.** Two gates, each with one count on its sign as its lane indicator, one reader, three badges, one spill, one wet-floor sign. Nothing else in the room may look like a badge, reader, gate or value display.

**Telling the lanes apart without colour:** a large floor numeral, left or right position, a light runner with a dark border against the reverse, light or dark gate trim, and the word IF or ELSE on the front of the gate's sign. Open or shut also shows in the arm and the number, not only in the red or green lights.

**Obstacle.** The spill covers the direct diagonal from the lift to lane 1. The player goes around the front of the wet-floor sign and up the open strip beside the badge table. Lane 1 stays usable, which C1 and C4 need.

## Sources

| Source | What it requires |
| --- | --- |
| `floor-challenge-guide.md`, Floor 10 | Objective: route visitors through one of two lanes. Props: two-lane gate, badge reader, lane indicators. Obstacle: a spill blocks one approach; use the open walkway |
| `floor-asset-guide.md`, floor 10 row | Symmetrical, high-contrast lane colours. ENV-01, SEC-01, SEC-02, PRP-01, UI-01, UI-02. Duplicate gate modules and add a divider; lane colours and labels set in Godot. OBS-03 spill beside one approach. The floor no longer places a UI-01 board: by user decision its words are on the gate headers |
| `floor_09_badge_gate.md` | Same shell and measurements, the gate and barrier family, badge captions |

## Room measurements

| Item | Measurement |
| --- | --- |
| Floor | usable x -6.88 to 6.88, z -5.05 to 4.45: about 13.7 × 9.5 m |
| Lift | left wall, opening z 0.10 to 1.70. The only entrance. Landing kept clear: x -6.88 to -5.40 |
| Windows | left rear z -3.50 to -2.70, left front z 2.80 to 3.60; right z -2.50 to -0.70 and -0.40 to 1.40 |
| Pilaster feet | 0.26 m tall. Back wall to z -4.95: x ±2.89 to ±3.31 and the corners from ±6.54. Left x to -6.76: z -1.81 to -1.39. Right x from 6.76: z -3.81 to -3.39, -0.76 to -0.34, 1.36 to 1.76 |
| Video wall | x -2.76 to 2.76, front z -4.73, **bottom y 0.87**: it does not reach the floor |
| Run console | already in the shell: x -0.34 to 0.34, z 1.78 to 2.42 |
| Player | `body_radius` 0.22 in `core/scripts/core/paper_doll_walker.gd`: 0.44 m wide. Its collision is one sphere, y 0.05 to 0.49 |

## Top-down plan

One character is about 0.25 m, so thin pieces look thicker than they are. The back wall is at the top; +X is right and +Z is toward the camera.

```
x: -7                       0                           +7
# KKK DDDDDD      VVVVVVVVVVVVVVVVVVVVVV       hhh       # z -4.9
# KKK         PPP            |           PPP   hhh       #
# KKK         PPP            |           PPP   hhh       #
# KKK         PPP            |           PPP   hhh       #
# KKK                        |              ddddddddd    # z -3.9
# KKK                        |              ddddddddd    #
# KKK                        |              ddddddddd    #
#                            |              ddddddddd    #
#                            |                           # z -2.9
#                            |                           #
#                  ::::::    |   %%%%%%                  #
#                GG::::::G      G%%%%%%GG                #
# ---------------GGaaaaaaG------GaaaaaaGG--------------- # z -1.9
#               |GG::::::G      G%%%%%%GG|               #
#               || ::::::   RR   %%%%%% ||               #
#               || ::1:::   RR   %%%2%% ||               #
#               || ::::::        %%%%%% ||               # z -0.9
# LL            || ::::::        %%%%%% ||            LL #
# LL            |ssss                   ||            LL #
# LL            |ssss                   ||            LL #
#                ssss     TTTTTT             ~~~~~~~~~~~ # z 0.1
#==MM===         ssss     T0T1T2             ~~~~~~~~~~~ #
#==MM===         ssss     TTTTTT             ~~~~~~~~ccc #
#=======         ssss                        ~~~~~~~~ccc #
#=======         ssss                        ~~ttt~~~ccc # z 1.1
#=======          ww                         ~~ttt~~~ccc #
#=======          ww                         ~~ttt~~~ccc #
#                           CC               ~~ttt~~~ccc #
#                           CC               ~~ttt~~~ccc # z 2.1
#                           CC               ~~ttt~~~ccc #
#                                            ~~~~~~~~ccc #
# ooo                                        ~~~~~~~~~~~ #
# ooo                                        ~~~~~~~~~~~ # z 3.1
#                                                        #
# PPP                                                PPP #
# PPP                                                PPP #
# PPP                                                PPP # z 4.1
#                                                        #
```

| Symbol | Piece | Symbol | Piece |
| --- | --- | --- | --- |
| `:` / `%` | lane 1 runner (light) / lane 2 runner (dark) | `G` / `a` | scanner gate side panel / gate arm (shut), under the header with IF (left gate) or ELSE (right gate) |
| `-`, double pipe | barrier line (with `BarrierCentre` between the gates), side rails | single pipe at x 0 | divider |
| `R` | badge reader | `T` 0 1 2 | badge table and badges |
| `s` / `w` | spill / wet-floor sign | `C` | Run console (shell) |
| `D` / `K` | security door / filing cabinets | `d` / `h` | guard desk / chair |
| `~` `c` `t` | waiting rug, chairs, low table | `L` `P` `o` | floor lamp, planter, side table |
| `=` | lift landing (keep clear) | `V` | video wall |
| `M` | player start | | |

## Zones

| Zone | Job | Anchor | Contents | Extent |
| --- | --- | --- | --- | --- |
| 1 Arrival | step out of the lift and notice the spill | the lift | lamp, side table with papers, planter, spill, wet-floor sign | x -6.88 to -1.9, z -0.75 to 4.1 |
| 2 Two-lane checkpoint (focal point) | pick a badge, present it, take a lane | the gate pair on the centre line | badge table, badges, reader, two scanner gates with IF or ELSE and a count screen on each header, `BarrierCentre`, runners, rails, Run console | x -3.1 to 3.1, z -2.6 to 2.4 |
| 3 Secure side | show where each lane leads | the security door (left), the guard desk (right) | divider, door, cabinets, desk, chair, papers, two planters | x -6.8 to 6.8, z -5.07 to -2.0 |
| 4 Waiting | visitors wait their turn | the rug | three chairs, low table with papers, lamp, planter | x 4.0 to 6.75, z -0.75 to 4.1 |

## Layout

`Props` and its group nodes sit at the origin with scale 1, so every position is a world position. Scenes are in `features/world/scenes/objects/`. Turn is rotation around Y. Labels and panels face +Z unless noted.

### `Props/Checkpoint`

| Piece | Scene | Asset | Position | Turn | Scale | Label and finish | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ScannerGate1` | `scanner_gate` | SEC-02 | (-1.80, 0, -2.00) | 0° | 1.0 | side trim `lane_cream`, lights `no_red` while shut, `LaneWord` "IF", `Text` "0" | yes; the arm only while shut |
| `ScannerGate2` | `scanner_gate` | SEC-02 | (1.80, 0, -2.00) | 0° | 1.0 | side trim `lane_navy`, lights `no_red` while shut, `LaneWord` "ELSE", `Text` "0" | yes; the arm only while shut |
| `BarrierCentre` | `barrier_panel` | decor | (0, 0, -2.05) | 0° | 0.75 | `trim_amber`. Fills the gap between the gates | yes |
| `BarrierL1` | `barrier_panel` | decor | (-3.85, 0, -2.00) | 0° | 1.0 | `trim_amber` | yes |
| `BarrierL2` | `barrier_panel` | decor | (-5.80, 0, -2.00) | 0° | 1.0 | `trim_amber` | yes |
| `BarrierR1` | `barrier_panel` | decor | (3.85, 0, -2.00) | 0° | 1.0 | `trim_amber` | yes |
| `BarrierR2` | `barrier_panel` | decor | (5.80, 0, -2.00) | 0° | 1.0 | `trim_amber` | yes |
| `RailLeft` | `barrier_panel` | decor | (-2.95, 0, -0.95) | 90° | 1.0 | `trim_amber` | yes |
| `RailRight` | `barrier_panel` | decor | (2.95, 0, -0.95) | 90° | 1.0 | `trim_amber` | yes |
| `Runner1` | `rug` | decor | (-1.80, 0, -1.60) | 90° | 0.75 | field `runner_cream`, border `lane_navy` | no |
| `Runner2` | `rug` | decor | (1.80, 0, -1.60) | 90° | 0.75 | field `lane_navy`, border `runner_cream` | no |
| `BadgeTable` | `low_table` | decor | (0, 0, 0.30) | 0° | 1.5 | walnut | yes |
| `BadgeToken0` | `badge_token` | PRP-01 | (-0.45, 0.45, 0.30) | 0° | 1.5 | `Text` "0" | no |
| `BadgeToken1` | `badge_token` | PRP-01 | (0, 0.45, 0.30) | 0° | 1.5 | `Text` "1" | no |
| `BadgeToken2` | `badge_token` | PRP-01 | (0.45, 0.45, 0.30) | 0° | 1.5 | `Text` "2" | no |
| `BadgeReader` | `badge_reader` | SEC-01 | (0, 0, -1.30) | 0° | 1.5 | `paint_steel` | yes |

**Scanner gates (user request, 2026-12-26):** the user sent a photo of a walk-through metal detector and asked for the gate to look like it. The user then had it redesigned and picked a rounded arch (2026-12-26). Each gate is 2.13 × 2.48 × 0.85 m: one curved steel frame with a stripe in the lane colour, one light on each leg, a striped arm, and a small sign on the front tilted 45 degrees up to the camera. The sign has the lane word in the middle, with the count centred below it. The open lane is 1.45 m wide. The gates replace the swing gates, their end posts and the two separate counters.

To open a gate, puzzle code does four things:

1. Turn `Model/scanner_gate_arm` +90° about Y. It swings behind the gate, to about z -3.55.
2. Disable `Body/ArmCollision`.
3. Clear the surface 0 override on `Model/scanner_gate_lights`, so the model's own green shows.
4. Set the gate's `Text` to the lane number.

Keep the strip behind each gate clear back to z -3.55 for the arm.

**Words on the gates (user decision, 2026-12-26):** IF and ELSE are on the gates' own tilted signs, not on board signs and not on top of the gates. The space where the signs stood, outside the side rails, stays empty.

Header labels are `Label3D` children of `scanner_gate.tscn`, so positions are local to the gate. Both use Fredoka, `font_size` 128, `pixel_size` 0.0033 and an outline the same colour as the text. They are stretched upward because the steep camera flattens the letters.

| Label | Text | Position on the gate | Scale | `outline_size` | Colour |
| --- | --- | --- | --- | --- | --- |
| `LaneWord` | "IF" on `ScannerGate1`, "ELSE" on `ScannerGate2` | (-0.003, 2.3382, 0.1996), tilted 45° | (0.83, 0.83, 1) | 20 | navy on lane 1, cream on lane 2 |
| `Text` | "0" at rest | (0, 2.1173, 0.4291), tilted 45° | (0.65, 0.65, 1) | 22 | yellow (0.961, 0.784, 0.259) |

Flat labels are floor-owned `Label3D` nodes in this group, not children of the scaled props. Font Fredoka, rotation X -90°, outline colour the same as the text.

| Label | Text | Position | `pixel_size` | `font_size` | `outline_size` | Colour |
| --- | --- | --- | --- | --- | --- | --- |
| `LaneNumber1` | 1 | (-1.80, 0.03, -1.10) | 0.0065 | 128 | 24 | `lane_navy` |
| `LaneNumber2` | 2 | (1.80, 0.03, -1.10) | 0.0065 | 128 | 24 | `lane_cream` |
| `BadgeCaption0` | 0 | (-0.45, 0.456, 0.57) | 0.0035 | 64 | 14 | `lane_cream` |
| `BadgeCaption1` | 1 | (0, 0.456, 0.57) | 0.0035 | 64 | 14 | `lane_cream` |
| `BadgeCaption2` | 2 | (0.45, 0.456, 0.57) | 0.0035 | 64 | 14 | `lane_cream` |

### `Props/Obstacle`

| Piece | Scene | Asset | Position | Turn | Scale | Collision |
| --- | --- | --- | --- | --- | --- | --- |
| `FloorSpill` | `floor_spill` | OBS-03 | (-2.40, 0.007, 0.30) | 90° | 1.5 | yes |
| `WetFloorSign` | `wet_floor_sign` | OBS-03 | (-2.40, 0, 1.40) | 0° | 1.5 | yes |

### `Props/SecureSide`

| Piece | Scene | Asset | Position | Turn | Scale | Finish | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Divider` | `barrier_panel` | decor | (0, 0, -3.55) | 90° | (1.2, 1, 1) | `trim_amber` | yes |
| `SecurityDoor` | `security_door` | decor | (-5.00, 0, -5.07) | 0° | 1.0 | `trim_amber` | yes |
| `Cabinet1` | `filing_cabinet` | decor | (-6.40, 0, -4.55) | 90° (drawers +X) | 1.5 | steel | yes |
| `Cabinet2` | `filing_cabinet` | decor | (-6.40, 0, -3.75) | 90° (drawers +X) | 1.5 | steel | yes |
| `PlanterLeft` | `floor_planter` | decor | (-3.30, 0, -4.55) | 0° | 1.0 | as is | yes |
| `PlanterRight` | `floor_planter` | decor | (3.30, 0, -4.55) | 0° | 1.0 | as is | yes |
| `Desk` | `office_desk` | FUR-01 | (4.90, 0, -3.60) | 0° (counter +Z) | 1.5 | walnut, steel body | yes |
| `DeskPapers` | `paper_stack` | decor | (5.45, 0.93, -3.70) | 0° | 1.5 | as is | no |
| `DeskChair` | `office_chair` | decor | (4.90, 0, -4.55) | 0° | 1.5 | `cloth_slate` | yes |

### `Props/Waiting`

| Piece | Scene | Asset | Position | Turn | Scale | Finish | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Rug` | `rug` | decor | (5.35, 0, 1.60) | 90° | (1.2, 1.5, 1.5) | field `cloth_slate` | no |
| `Chair1` | `visitor_chair` | decor | (6.30, 0, 0.80) | -90° (faces -X) | 1.5 | `trim_amber` | yes |
| `Chair2` | `visitor_chair` | decor | (6.30, 0, 1.60) | -90° (faces -X) | 1.5 | `trim_amber` | yes |
| `Chair3` | `visitor_chair` | decor | (6.30, 0, 2.40) | -90° (faces -X) | 1.5 | `trim_amber` | yes |
| `LowTable` | `low_table` | decor | (4.95, 0, 1.60) | 90° | 1.5 | walnut | yes |
| `Papers` | `paper_stack` | decor | (4.95, 0.45, 1.60) | 0° | 1.5 | as is | no |
| `Lamp` | `floor_lamp` | decor | (6.45, 0, -0.45) | 0° | 1.5 | shade `lane_cream` | yes |
| `Planter` | `floor_planter` | decor | (6.35, 0, 3.75) | 0° | 1.0 | as is | yes |

### `Props/Arrival`

| Piece | Scene | Asset | Position | Turn | Scale | Finish | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Lamp` | `floor_lamp` | decor | (-6.45, 0, -0.45) | 0° | 1.5 | shade `lane_cream` | yes |
| `SideTable` | `side_table` | decor | (-6.40, 0, 2.95) | 0° | 1.5 | `paint_steel` | yes |
| `Papers` | `paper_stack` | decor | (-6.40, 0.60, 2.95) | 0° | 1.5 | as is | no |
| `Planter` | `floor_planter` | decor | (-6.35, 0, 3.75) | 0° | 1.0 | as is | yes |

### Finishes

Floor-owned materials, set as surface overrides on this floor's instances only. Duplicate the original material and change only its albedo.

| Material | Albedo | Mesh and surface index |
| --- | --- | --- |
| `lane_cream` | Color(0.957, 0.925, 0.847) | `ScannerGate1` `scanner_gate_body` 2; both lamps `floor_lamp_body` 2 |
| `lane_navy` | Color(0.173, 0.227, 0.306) | `ScannerGate2` `scanner_gate_body` 2; `Runner1` `rug_body` 1; `Runner2` `rug_body` 0 |
| `no_red` | Color(0.8157, 0.3373, 0.2941) #d0564b | both `scanner_gate_lights` 0 while shut |
| `runner_cream` | Color(0.78, 0.74, 0.66) | `Runner1` `rug_body` 0; `Runner2` `rug_body` 1. Darker than `lane_cream` so it does not wash out in daylight |
| `trim_amber` | Color(0.8353, 0.6196, 0.2941) | all eight `barrier_panel_body` 3; `security_door_body` 3; `Chair1`-`3` `visitor_chair_body` 3 |
| `cloth_slate` | Color(0.298, 0.325, 0.361) | `Waiting/Rug` `rug_body` 0; `office_chair_seat` 2 |
| `paint_steel` | Color(0.56, 0.60, 0.64) | `badge_reader_reader` 2; `side_table_body` 0; `office_desk_body` 3, `office_desk_counter` 2, `office_desk_drawer_1`-`3` 0; `filing_cabinet_body` 2, `filing_cabinet_drawer_1`-`3` 0 |
| `paint_steel_dark` | Color(0.42, 0.46, 0.50) | `filing_cabinet_body` 3; `filing_cabinet_drawer_1`-`3` 2 |
| `wood_walnut` | Color(0.42, 0.275, 0.188) | both `low_table_body` 0; `office_desk_body` 0; `office_desk_counter` 0 |
| `kraft_walnut` | Color(0.478, 0.337, 0.22) | both `low_table_body` 2 |

### Scene root

Attach `features/gameplay/scripts/floor_object_config.gd` to `Floor10TwoLaneEntry`, as floor 9 does. `interactive_objects` lists, under `Props/Checkpoint`: `ScannerGate1`, `ScannerGate2`, `BadgeToken0`, `BadgeToken1`, `BadgeToken2`, `BadgeReader`.

### Routes and clearances

The player is 0.44 m wide. Every route passes:

| Route | Clear width | Spare past 0.44 m |
| --- | --- | --- |
| Around the front of the wet-floor sign | 2.8 m | 2.36 |
| Between the wet-floor sign and the Run console | 1.84 m | 1.40 |
| Open strip between the spill and the badge table, to lane 1 | 1.25 m | 0.81 |
| Badge table to Run console, to lane 2 | 1.09 m | 0.65 |
| Badge table to the right rail | 2.2 m | 1.76 |
| Badge table to reader | 0.99 m | 0.55 |
| Through each open gate | 1.45 m | 1.01 |
| Barrier to the front of the guard desk | 0.93 m | 0.49 |
| Right rail to the waiting rug | 0.98 m | 0.54 |
| Beside the desk to the guard's chair (staff only) | 0.77 m | 0.33 |

Gaps that should stop the player:

| Gap | Width | Stops a 0.44 m player |
| --- | --- | --- |
| Gate side to `BarrierCentre` | 0.022 m | yes |
| Gate side to its side rail | 0.025 m | yes |
| `BarrierL1` / `R1` to the gate side | 0.035 m | yes |
| Between the two panels on each side | 0.05 m | yes |
| `BarrierL2` / `R2` to the side wall | 0.13 m | yes |
| `Divider` front end to `BarrierCentre` | 0.315 m | yes |
| `Divider` back end to the visible back wall | 0.38 m | yes |
| Under a shut gate arm | none; the arm's collision reaches the floor | yes, but see Open problems |

`BarrierCentre` to `BadgeReader` is 0.48 m between collision boxes. It is not a route.

A headless check of the built floor on 2026-12-26 ran the walker's own physics query (sphere, radius 0.22, 0.05 m off the floor) from the lift. With both gates shut, the secure side cannot be reached. Lane 1 open leads only to the left half and the security door; lane 2 open leads only to the right half and the guard's chair. It is not a played walk-through.

## Style check

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | Four separate zones, each with one job and an anchor | 5 |
| R2 Focal point | The checkpoint is symmetrical on the centre line, under the video wall and floor board | 5 |
| R3 Alignment | Square turns on a 0.05 m grid. Table-top captions, prop heights and the door's wall offset are fine offsets | 5 |
| R4 Groupings | Every puzzle prop belongs to the checkpoint. The arrival side table and planter are a small group | 4 |
| R5 Clearance | Player routes are 0.93 m or more. The guard's way behind the desk is 0.77 m | 4 |
| R6 Balance | Lamps, planters, cabinets and desk are spread out. The front-left is lighter than the front-right | 4 |
| R7 Restraint | Roughly three quarters of the floor is uncovered. The eight barrier panels are the most repeated piece, with two tall gates. There are no sign boards | 4 |
| R8 Palette | One amber accent. The yellow wet-floor sign is near it in colour but has its own shape. The gate lights use red for shut and green for open, which keeps the colours' meaning | 4 |
| R9 Storytelling | Each lane has a visible destination. The spill has no visible source | 4 |
| R10 Readability | At 1280x720 the lane numbers, the captions, IF, ELSE and both counts read clearly. Each word sits centred above its count. Nothing stands in front of the signs | 4 |

**Room-critic score:** 4.2 on average, R10 at 4, with no required fixes. Given on 2026-12-26 before the rounded arch gates; not scored since.

**Weak spot:** the security door and waiting corner sit where they do on floor 9.

## Props test

`test_floor_10_props.gd` runs headless, like floor 9's, and checks:

- **Counts:** two `scanner_gate`, one `badge_reader`, three `badge_token`, eight `barrier_panel`, no `display_board`, one `floor_spill`, one `wet_floor_sign`.
- **Transforms:** position, turn and scale of every piece in `Checkpoint` and `Obstacle`, and of `Divider`.
- **Labels:** badges "0", "1", "2" with matching captions; lane numbers "1" and "2" on the matching runner; `LaneWord` "IF" on `ScannerGate1` and "ELSE" on `ScannerGate2`; both sign counts "0" at rest. The position and scale of the words and digits are checked too.
- **Lane finishes:** `ScannerGate1` and `ScannerGate2` trim differs, both gates' lights are `no_red` at rest, and the two runners have reversed field and border. The albedo of `lane_cream`, `lane_navy` and `runner_cream` is checked against Finishes, and the colour of both words and both counts is checked.
- **Scene root:** `interactive_objects` holds exactly the six paths above and each one resolves.
- **Player:** the floor has an `OperationsManager` with `collide_with_world` on.
- **Gate line at z -2.00:** with both arms shut, no gap of 0.44 m or more from wall to wall. With one arm open, the only such gap is that lane, 1.45 m wide. Each shut arm's collision reaches the floor. Floor 9's stricter seam limit does not fit here, because this line has 0.13 m gaps at the walls by design. The gaps at both ends of `Divider` stay under 0.44 m.
- **Obstacle:** the spill and sign leave at least 0.9 m between the spill and `BadgeTable`, and both lanes can be reached from the lift.
- **Collisions:** no box overlaps another, leaves the room, clips a pilaster foot or enters the lift landing (x -6.88 to -5.40, z 0.10 to 1.70).
- **Not covered:** the test does not move the player against a shut gate (see Open problems).

## Missing models

None. `scanner_gate.glb` and `scanner_gate.tscn` were built for this floor on 2026-12-26; every other piece uses an object scene that already existed.

## Decisions

Decided by the user on 2026-12-26.

| Question | Decision |
| --- | --- |
| What do the two lane indicators show? | Both start at 0. After Run, only the chosen lane's indicator shows 1 or 2, and its arm opens. The indicator is now the screen in each gate's header |
| Does the spill close a lane? The challenge guide says "blocks one approach"; the asset guide says "beside one approach" | It blocks only the direct path. Lane 1 stays usable |
| Where do IF and ELSE go? | On the metal detectors' own signs: "IF" on lane 1's gate, "ELSE" on lane 2's (user decision 2026-12-26). This replaces two board signs beside the lanes, which had replaced a single "IF \| ELSE" board, all on the same day |
| Which badges are on the table? | Three: 0, 1 and 2 |
| Does the secure side stay divided? | Yes. `Divider` moved to z -3.55 at 1.2 times the length (2.28 m), so the player cannot pass either end |
| What do the gates look like? | Walk-through scanner gates, after the user's photo of a metal detector |
| Does the player collide with the room? | Yes. `OperationsManager` has `collide_with_world` on |

## Open problems

Found on 2026-12-26 while checking the approved layout against the player's size, and still undecided.

| Problem | Detail | Recommendation |
| --- | --- | --- |
| The player sometimes slips through a shut gate | In random-walk stress tests the player got through in 7 and in 13 of 3000 runs. The likely cause is `_sweep()` in `core/scripts/core/paper_doll_walker.gd`, which stops exactly at a surface | Stop 2 mm short of the surface. That gave 0 of 3000 in a scratch test. It changes shared player code, so it needs the user's approval |

### Known limits

- **Collision applies only when the floor scene runs on its own.** `main_gameplay.gd` lists only floors 1 and 2, and its own player has collision off. It also keeps the player at z -3.6 or nearer the camera, which would put the security door and the guard's chair out of reach.
- **Floor 9 only:** its gate still uses `gate_section.tscn`, whose arm collision starts at y 0.495, so the player (0.49 m tall) fits under it when shut. Floor 10 no longer uses that scene. The fix would be to extend `ArmCollision` to the floor (size y 0.69, centre y 0.345).
