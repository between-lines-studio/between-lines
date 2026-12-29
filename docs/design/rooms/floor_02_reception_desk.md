# Floor 2: Reception Desk, room layout

| Detail | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_02_reception_desk.tscn` |
| Room shell and lighting | `room_shell_lounge.tscn` (`RoomShellLounge`), `lighting_afternoon.tscn` (`LightingAfternoon`, lamps tinted cool white #e8f0ff in the floor scene), `PreviewCamera`, `Flicker` (keep as is) |
| Theme | `features/world/resources/office/themes/floor_02_reception_desk.tres` (walls white #ebf0f7, tiles cool grey, trim blue #668db0) |
| Concept | Reassignment |
| Revision 4 (2026-12-27) | **The chair count moves onto the dolly.** User request: "remove the counter in chairs, create a counter in creative way maybe put it in the dolly." `Waiting/ChairCounter` (with its "C" caption) goes. Facilities' chair dolly becomes the one home for `chairs`: a count plate clipped to its push handle, under a "SET OUT" tab, shows how many chairs are set out on the rug. A table plant fills the freed spot on the waiting table. Approved and built 2026-12-27 (the "SET OUT" caption sits at z -0.364, 6 mm in front of the tab, not -0.368). See "Revision 4" |
| r4 follow-up (2026-12-27) | Tour sign removed at the user's request ("no tour signs"). `Props/TourPoint/TourSign` (`welcome_sign.tscn`, "TOURS MEET HERE") goes. The tour group stays in the lore: it arrives in C1 and needs badges in C2, and it waits on the rug. Nothing replaces the sign |
| Revision 3 (2026-12-27) | **"The Morning Rush", playable desk.** User request: "fix ana's reception desk. change the badge tray, reuse the ones in floor 1. create a new object from blender that is forms related for c4. do the same for chairs. do a creative way on how to set implement c3 chair task." The reception counter becomes floor 1's straight hand-out counter (two `registration_desk`s, white with blue panels) with Ana centred behind it. Every piece the player picks or drops stands **side by side along the counter front**, each with its own front selection panel (floor 1's revision 14 amendment). C2 uses a four-hook badge stand and an endless badge supply. C4 gets a visitor-form in-tray with an endless form pad, and its count plate replaces `FormCounter`. C3 gets a Facilities chair dolly: the player unloads six chairs onto the rug, then loads three back for the meeting upstairs. The revision also folds in the r2 review fixes. Sections changed in r3 are marked **(r3)** |
| Revision 2 (2026-12-27) | Built and reviewed. Removed Hana and the manager cubicle, moved the waiting group 1.0 m back, and added the coffee station, the forms cabinet, the sign-repair kit (step ladder and toolbox) and the "CHAIRS ON LOAN" notice. r3 removes the notice and moves the cabinet |
| Receptionist (r3) | Ana (`ana.tscn`, node `Ana` at the floor root, scale 1.34, `seated` and `using_computer` on), **centred at (0, 0.12, -2.8)** behind the guest monitor, facing the camera (was (-1.11, 0.12, -2.7), behind the left half). `Reception/ReceptionChair` (`office_chair`) is behind her and `Reception/ReceptionLaptop` is on the desk's back strip. She has no collision and no part in the challenges |
| Status | **Revision 4: Built** (2026-12-27; approved by the user 2026-12-27, including the `CaptionTab`). The props test passes; the dolly plate shows `chairs` at runtime once `sync_chair_props` writes it (gameplay-engineer). **Revision 3 and its fix round: Built** (2026-12-27). The user approved r3 with the chair-dolly code. After the fix round the room-critic scores 4 on every rule, the floor-checker finds no scene or code errors, the quality review passed and play2.gd passes 21/21. Revision 2 is built; revision 1 was approved and built |
| Test | `features/world/tests/unit/objects/test_floor_02_props.gd` (exists, written for r3; updated for the r3 fix round and for r4) |

## Revision 4 (approved and built): the chair count lives on the dolly

**The user (2026-12-27):** "for floor 2, remove the counter in chairs, create a counter in creative way maybe put it in the dolly."

r4 removes `Waiting/ChairCounter` and its "C" caption. The Facilities chair dolly (`Waiting/ChairDolly`) becomes the only home for `chairs`. Nothing else changes: no challenge prop moves, and the six chair spots, the rug, the dolly's place (4.25, 0, 2.1) and every other value home stay as built. Where the r3 sections below say "chair display" or `ChairCounter`, read "the dolly's count plate".

### What exists today (checked in the working tree)

- `chair_dolly.glb` (0.600 × 0.950 × 0.798 native, placed at 1.5): a kraft deck (top y 0.14) on casters; a brass push handle at the -Z end, with uprights at x ±0.265, a crossbar near y 0.55 and a top bar at y 0.941 (z -0.391 to -0.361); the six folded chairs `Load1`-`Load6` (y 0.14 to 0.41); a teal strap; and the "FACILITIES" tag. The tag is tiny (0.06 × 0.044, kraft, at y 0.538-0.582 on the strap) and has no printed text in the model, so it cannot carry a number.
- `chair_dolly.tscn`: `Model` and `Body/Collision` only. No `CountPlate`, no labels.
- `room_chair_supply.gd`, `sync_chair_props(room, chair_count)`: it shows `Load1`…`LoadN` on every spare store for the chairs still loaded. Then it writes `chair_count` into every counter whose `_counter_mirror_keys` entry is `chairs` (r3's `chair_counter`), through `_set_counter_label_text`. It runs at bind (value 0, `room_concept_actions.gd` line 202), after every set-out and put-away (`_move_chair`), on floor 1's count path (line 580) and on reset (line 283).
- `room_concept_actions.gd`, `_apply_value_display(object_id, text)`: it writes `CountPlate/Text` under the slot's visual root, and the slot indicator's value readout. Trays use it, and that is how the badge stand's and the in-tray's plates update. Nothing calls it for a spare store today.
- The mirror path (`COUNTER_DISPLAY`, `mirror_key`): a counter whose id is `<kind>_counter`, where a `<kind>s` concept exists, inspects instead of stepping. `set_counter_value` refuses it, so the typed-value prompt never opened on `ChairCounter`. Removing it takes away no typing home.

### Brainstorm: four ways to put the count on the dolly

| # | Option | How it shows `chairs` | Camera readability | Lore fit | R1-R10 | New code and models | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A | **Handle count plate with a "SET OUT" tab** | the same count plate the badge stand and in-tray use (`registration_counter.tscn`) as `CountPlate`, clipped to the push handle's +Z face, above the stack; a cream tab on the top bar reads "SET OUT" | **best.** At 0.47 × 0.31 m placed, it is 1.5× the counter plates and the nearest number to the camera (z 1.67, against the counter's -1.85). In the mock-up the "3" is the clearest digit in the room. The 60° camera sees it above the stack; the player using the dolly stands in front of it, but well below the sight line (head about 1.3 m; the line through the plate passes 3.5 m up where the player stands) | good. Facilities keeps a running count of the chairs it has set out, on its own trolley, like a hire-shop tally. When three go back, the plate drops to 3 as the stack grows | R2 improves (the bright display level with the counter goes); R7 adds no look-alike; R10 the plate faces +Z and reads; the tab adds 0.09 m of height | **1 line of code** (the store loop calls the existing `_apply_value_display`). Plate: none (scene child). Tab: a small model addition, optional | **recommended** |
| B | Flip-number "OUT" card on the FACILITIES tag | a flip-card on an enlarged tag shows `OUT n`; each change flips the card | weak. The tag hangs at y 0.54-0.58 behind the stack, about 0.09 m tall placed. It would need to be about 5× larger to read, and then it is option A in a tag's shape | very good: Facilities' own sign-out tag | R10 weak unless enlarged | a new, larger tag mesh (environment-artist), a `Text` label, and a flip animation (new tween code) unless it is a plain plate | rejected: more work than A, harder to read |
| C | Tally pegs on the handle | six pegs; one marker hangs per chair set out (`Tally1`-`6` shown when N <= `chairs`, a copy of the `Load` loop) | poor for the value. Six small markers must be counted, and a digit is what the floor's homes show | fair | **R7 fails:** markers on hooks read as badges, a counted prop on this floor. The dolly would also carry two opposite counts (6 - chairs folded chairs and `chairs` markers) | about 3 lines (copy the `Load` loop), plus pegs and six marker meshes in the GLB | rejected |
| D | Deck-edge readout strip | a slim digit strip on the deck's front lip (+Z face, y 0.07-0.14) | poor. Low and almost edge-on at 60°, and hidden by the player standing in front to use the dolly | fair (a trolley's ID strip) | R10 fails | 1 line of code; a new strip model (the plate is too tall for the lip) | rejected |

Also rejected without a column: a sign-out clipboard hung on the handle. It is loose paper on a floor that counts forms (R7).

**Recommendation: A.** It reuses the plate players already read on the stand and the in-tray ("a plate on the holder shows its value"), and it is the most readable number in the room. It needs one line of code and no change to the dolly model for the digit.

### What the number counts, and how it avoids confusion

The plate shows **`chairs`, the chairs set out on the rug**: 0 at the start, 1…6 while setting out, then 5, 4, 3. It must, because the floor's rule is that each variable's home shows that variable. Showing the chairs still on the dolly (6 - `chairs`) would be a second, derived number. It would also say 0 when `chairs = 6`, and only agree with `chairs` at the end by coincidence (6 - 3 = 3).

The dolly holds 6 - `chairs` folded chairs, so a player might read "the dolly says 0, but it holds 6". The design answers this in five ways:

1. **The tab says what is counted.** "SET OUT" sits on the top bar, directly over the digit. These are the challenge's own words ("set six chairs out"). At the start the dolly reads "SET OUT 0" while it is full and the rug is empty.
2. **The number moves against the stack.** Each use lifts a chair off, the stack drops by one, the chair lands on the rug, and the plate climbs by one, all in the same moment. Putting a chair back runs the other way. A player sees that the number follows the rug, not the stack.
3. **In the camera view, the rug is right behind the plate.** The handle is on the rug side, so the plate is framed by the rug and the chairs on it.
4. **One numeral on the dolly.** The folded chairs are flat and unnumbered; the plate is the only number.
5. **The log and the hover readout agree.** Each move logs "Chair placed └── chairs = N" (existing). `_apply_value_display` also sets the dolly indicator's value readout, as it does for the trays.

At the end, three chairs are on the rug, three are folded on the dolly, and the plate says 3. That is the same final state r3 accepted. Now the 3 sits on the dolly's own "SET OUT" plate, which says exactly what it counts. If playtests still show players reading the stack, the r3 fallback still applies: hide the loads of chairs put away during C3 (the chairs "went upstairs").

### Changes

**Object scene `chair_dolly.tscn` (set-dresser).** Values are native, local to the dolly (the floor places it at 1.5):

| Node | Scene or type | Position | Scale | Turn | Faces | Collision | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CountPlate` | `registration_counter.tscn` (the stand's and in-tray's plate, with its `Text` "0") | (0, 0.79, -0.29) | 0.75 | 0° | +Z (the plate's own 30° tilt toward the camera) | no | bounds x ±0.158, y 0.69-0.897, z -0.347 to -0.218. That is 0.11 m inside each upright, 0.044 m under the top bar, 0.11 m over the tag, 0.28 m over the full stack (0.41), and 0.014 m in front of the handle tube |
| `CaptionTab` | from `chair_dolly.glb` (see "Missing models") | (0, 0.995, -0.376) | 1 | 0° | +Z | no | a plain cream tab standing on the top bar |
| `Caption` | `Label3D`, fredoka, `font_size` 64, `pixel_size` 0.0012, `modulate` ink #5a3217, `outline_size` 0, text "SET OUT" | (0, 0.995, -0.364) | 1 | 0° | +Z | no | 0.006 in front of the tab's face (z -0.370), to avoid z-fighting. Fits the 0.40 tab (about 0.34 wide) |

The dolly's collision box is unchanged (0.60 × 0.95 × 0.80 at y 0.475). The plate is inside it, and the tab rises 0.09 above it. Placed, the tab top is at 1.56 m, below the coat stand (1.88).

**Floor scene `floor_02_reception_desk.tscn` (set-dresser):**

| Change | Node | Scene | Local (in `Waiting`, scale 1.5) | World centre; footprint | Turn | Collision |
| --- | --- | --- | --- | --- | --- | --- |
| remove | `Waiting/ChairCounter` and its `Caption` "C" | - | was (0, 0.3, -1.1) | was (4.25, 0.45, -2.65) | - | - |
| remove from `interactive_objects` | `Props/Waiting/ChairCounter` | - | - | 14 paths become **13** (the binder adds RunConsole as the 14th slot) | - | - |
| add | `Waiting/TablePlant` | `table_plant.tscn` | (0, 0.3, -1.1), on the table top (top anchor y 0.300) | (4.25, 0.45, -2.65); x 4.03 to 4.47, z -2.86 to -2.44, top y 1.04 | 0° | no |
| keep | `Waiting/WaitingTable` | `low_table.tscn` | (0, 0, -1.1) | x 3.56 to 4.94, z -3.04 to -2.26 | 0° | as built |
| keep | `Waiting/ChairDolly` | `chair_dolly.tscn` (now with `CountPlate`, `CaptionTab`, `Caption`), label "Facilities Dolly" | (0, 0, 2.0667) | (4.25, 0, 2.1); plate centre (4.25, 1.19, 1.665) | 0° | yes |

**The freed spot.** The low table stays at the head of the rug. A bare table reads unfinished, and R4 asks for seating with a rug, a low table and a plant or lamp (the waiting lamp moved to the counter in the fix round). So it gets the `table_plant` (0.43 × 0.59 × 0.43 placed, green leaves in a terracotta pot): soft, low, not a chair, badge or form. The waiting zone's decor is the coffee station and the table plant: 2 items (the tour sign was removed in the r4 follow-up).

**Focal point and balance.**

- R2: the ChairCounter was a bright brass-and-black display at the back right, level with the counter (z -2.65 against the counter's -1.85), so it competed with the three homes on the counter. With it gone, the only number cluster at the back is Ana's counter, framed by the two lamps. The new plate is in the front-right corner, below the counter in the view and not between the counter and the camera. Expected R2: 4, possibly 5.
- R6: the front-right gains a bright digit on a 1.56 m dolly. That answers the coat stand (1.88 m) at the front left. The back right keeps the table with the plant and the coffee station. Expected R6: 4.
- **r4 follow-up, front row without the tour sign:** it still reads as balanced. The coat stand (x -4.75) and the dolly (x 4.25) now flank RUN (x 0) almost symmetrically on z 2.1; the sign at x 1.6 was the one off-axis piece. No replacement is needed. Optional, only if the critic flags the 3.5 m open stretch between RUN and the dolly: nothing; leaving it clear is the restraint R7 asks for.

### Code change (gameplay-engineer)

One line, in `features/world/scripts/concepts/room_chair_supply.gd`, `sync_chair_props`. Add it as the first statement in the store loop:

```gdscript
for store_id in room._spare_stores:
    room._apply_value_display(store_id, str(chair_count))
```

It writes the dolly's `CountPlate/Text` and its indicator readout. `sync_chair_props` already runs at bind (0), on each move, and on reset (0), so no other call is needed. Nothing else changes:

- the mirror path (`_counter_mirror_keys`, `COUNTER_DISPLAY` inspect) stays as generic code, and its unit tests (which build their own `ChairCounter`) still pass;
- floor 1 has no spare store, so it is unaffected;
- a dolly without a `CountPlate` is a no-op (`_set_counter_label_text` returns on null).

Optional tidy: the doc comment at the top of `room_chair_supply.gd` and the comment at line 663 of `room_concept_actions.gd` mention the chair display.

**Unit test** (`features/world/tests/unit/test_room_concept_actions.gd`): in `_bind_dolly_room`, add a `CountPlate` `Node3D` with a `Text` `Label3D` under `ChairDolly`. Check that it reads "0" after bind, "1" after one dolly use, "0" after putting that chair back, and "0" after a reset with chairs out.

### Props test (r4)

| Check | Change |
| --- | --- |
| Counts | `numeric_counter` 1 → **0**; `table_plant` 0 → **1** |
| Removed nodes | add `Waiting/ChairCounter` |
| Positions | drop `Props/Waiting/ChairCounter`; add `Props/Waiting/TablePlant` (4.25, 0.45, -2.65) |
| Texts | drop `ChairCounter/Caption` "C" and `ChairCounter/Text` "0"; add `Props/Waiting/ChairDolly/CountPlate/Text` "0" and `Props/Waiting/ChairDolly/Caption` "SET OUT" |
| Digit allow-list | replace `Waiting/ChairCounter/Text` with `Waiting/ChairDolly/CountPlate/Text` |
| Wiring | `interactive_objects` holds exactly **13** paths (no `ChairCounter`) |
| New check | `ChairDolly` has `CountPlate/Text` and `Load1`-`Load6` |
| r4 follow-up | `welcome_sign` 1 → **0**; add `TourPoint` to the removed nodes; drop the `Props/TourPoint/TourSign` position and its `Title` "TOURS\nMEET HERE" text check |
| Unchanged | every other count, position, panel, leg-room and overlap check |

### Zones (r4)

| Zone | Job | Anchor | Contents |
| --- | --- | --- | --- |
| 1 Arrival | step out of the lift and pick up the blue path | lift and first arrows | arrows; coat stand at the landing's front |
| 2 Check-in | the guide's reception board and the reader on the way in | `CheckIn/DisplayBoard` "VISITOR CHECK-IN" | board; badge reader at its right foot |
| 3 Front desk (focal point) | Ana, the guest monitor, badges (C2) and forms (C4) | the straight white counter on the centre line | counter; Ana with chair and laptop; the five front pieces; matched lamps at the back corners; forms cabinet (right) and ladder with toolbox (left) on the back wall |
| 4 Waiting and tours | C3, and where the tour group waits | the blue rug | rug; six chair spots; low table with **table plant (r4)**; Facilities chair dolly with its **"SET OUT" count plate, the `chairs` home (r4)**; coffee station (tour sign removed, r4 follow-up) |

### Top-down plan (r4)

One character is about 0.25 m, generated from the measured footprints. Back wall at the top, camera at the bottom. `:` outlines the zones (zone 4 is the rug box plus its front strip). The chair spots `V` are hidden until set out.

```text
####################FFFFFFFFFFFFFFFFF#####################  z -5.25
#vppp  pppp   pppppHHHttt:::::::::XXXX:pppSSSSSS:ppppppp #  z -5.00
#vppp  pppp   pppppHHHttt         XXXX pppSSSSSS ppppppp #  z -4.75
#vppp  pppp   pppppHHH            XXXX ppp       ppppppp #  z -4.50
#vppp  pppp   ppppp               XXXX ::        ppppppp #  z -4.25
#v               :                     ::          ppppp #  z -4.00
#v               :                     ::          ppppp g  z -3.75
#v               :                     ::          ppppp g  z -3.50
#v               OOO       oooo      OOO:          ppppp g  z -3.25
#v               OOO       AAAo      OOO~~~LlllLL~~ppppp g  z -3.00
#     :::::::::::OOO       AAAo      OOO~~~LlllLL~~ppppp g  z -2.75
#     BBBBBBBB  :: DDDDDDDDDDDDDDDDDDD :~~~LLLLLL~~ppppp g  z -2.50
#     BBBBBBBBRR:: bbbbbkDDnnnnDqDTTTT :~~~~~~~~~~~ppppp g  z -2.25
#     BBBBBBBBRR:: bbbbbkDDnnnnDqDTTTT :~~VVVV~VVV~ppppp g  z -2.00
#     BBBBBBBBRR:: bbbbbkDDnnnnDqDTTTT :~~VVVV~VVV~ppppp g  z -1.75
#                :::::::::::::::::::::::~~VVVV~VVV~ppppp g  z -1.50
w                                       ~~~~~~~~~~~ppppp g  z -1.25
w                           ^^          ~~VVVV~VVV~ppppp g  z -1.00
w                                       ~~VVVV~VVV~ppppp g  z -0.75
#pp                                     ~~VVVV~VVV~ppppp g  z -0.50
#pp                         ^^          ~~VVVV~VVV~ppppp g  z -0.25
E                           ^^          ~~VVVV~VVV~ppppp g  z +0.00
E ::::::::::                            ~~VVVV~VVV~ppppp g  z +0.25
E :   >> >>:>> >> >> >> >>  ^^          ~~~~~~~~~~~ppppp g  z +0.50
E :   >> >>:>> >> >> >> >>  ^^          ~~~~~~~~~~~ppppp g  z +0.75
E :        :                            :::::::::::ppppp g  z +1.00
E :        :                     ::::::::::::::::::ppppp g  z +1.25
E :        :                     :          ZNNZ   ppppp g  z +1.50
# :     YYY:               UUU   :          ZZZZ   ppppp g  z +1.75
# :     YYY:               UUU   :          ZZZZ   ppppp g  z +2.00
# :     YYY:               UUU   :          ZZZZ   ppppp g  z +2.25
#ppppppp   :                     :          ZZZZ   ppppp g  z +2.50
wppppppp::::                     ::::::::::::::::::ppppp g  z +2.75
wppppppp                                           ppppp g  z +3.00
wppppppp                                           ppppp g  z +3.25
#ppppppp                                           ppppp #  z +3.50
#ppppppp                                           ppppp #  z +3.75
#ppppppp                                                 #  z +4.00
==========================================================  z +4.25
```

| Mark | Meaning |
| --- | --- |
| `#` `=` `E` `w` `g` `F` `p` `v` | walls, front edge, lift, windows, glass wall, floor board (sign above), planters, living wall |
| `>` `^` `U` | floor arrows (obstacle path); RUN console |
| Zone 1 `Y` | coat stand |
| Zone 2 `B` `R` | check-in board; badge reader |
| Zone 3 `D` `b` `k` `n` `q` `T` | counter; on its front: badge stand, endless badge, guest monitor, endless form pad, form in-tray |
| Zone 3 `A` `o` `O` | Ana and her chair; the matched counter lamps |
| Zone 3 `X` `H` `t` | forms cabinet; step ladder and toolbox |
| Zone 4 `~` `L` `l` `V` | rug; low table with the **table plant (r4)**; six chair spots facing -X |
| Zone 4 `Z` `N` | Facilities chair dolly; **`N` its count plate and "SET OUT" tab on the handle, the `chairs` home (r4)** |
| Zone 4 `S` | coffee station (the tour sign `M` was removed in the r4 follow-up) |

### Style check (r4)

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones as r3; zone 4's home moves from the rug's head to the dolly, inside the same zone | 5 |
| R2 Focal point | the competing display level with the counter is gone; the counter, framed by the matched lamps, is the only number cluster at the back; the new plate is front-right, out of the counter-camera line | 4 |
| R3 Alignment | the plate and tab are centred on the dolly's axis (x 4.25), square to the walls; the plant is centred on the table, on the rug's axis | 5 |
| R4 Groupings | the rug has chairs, a table with a plant, and the dolly; the plate belongs to its prop like the stand's and in-tray's plates | 5 |
| R5 Clearance | no footprint changes; the plate is inside the dolly's collision box | 4 |
| R6 Balance | a bright digit front-right answers the coat stand front-left; the back right keeps the table plant and coffee station | 4 |
| R7 Restraint | waiting zone decor 2 (station, table plant; the tour sign went in the r4 follow-up); one display removed; no chair, badge or paper look-alikes | 5 |
| R8 Palette | the plate is the same brass and dark screen as the other plates; the tab is cream with ink text; no new colour | 5 |
| R9 Storytelling | Facilities' dolly keeps its own tally of the chairs it has set out, and the tally drops as three go back for the meeting | 5 |
| R10 Readability | the plate faces +Z, above the stack, 1.5× the other plates and nearest to the camera (the "3" read clearly in `f2_r4_mock_cam2.png`); the tab's words are small at the overview camera and read at the closer camera (`f2_r4_mock_close3.png`) | 4 |

### Missing models (r4)

| Model | Need | Purpose | Native size | Materials | Silhouette | Anchors |
| --- | --- | --- | --- | --- | --- | --- |
| `chair_dolly.glb`: add `CaptionTab` (a separate named object) | recommended, small. Without it, ship the plate alone, because a `Label3D` with no backing floats (seen in the mock-up) | the backing for the "SET OUT" words over the count plate | 0.40 × 0.09 × 0.012 | `paper_warm` face, `ink_outline` edge, two `brass_dark` clips over the top bar | a flat cream tab standing upright on the handle's top bar, bottom edge at y 0.95, centre (0, 0.995, -0.376), front face at z -0.37; **no printed text** (the scene's `Label3D` carries the words) | none |

No other model work: the plate reuses `registration_counter.tscn`, the plant reuses `table_plant.tscn`, and the dolly's `Load1`-`Load6` and tag are unchanged.

### Decisions and open questions (r4)

| Topic | Decision or question |
| --- | --- |
| Which option | **Recommendation: A**, the handle count plate with a "SET OUT" tab (see "Brainstorm") |
| What the number counts | `chairs`, the chairs set out on the rug, never the chairs on the dolly. **Recommendation:** accept, with the "SET OUT" tab and the five guards above |
| Challenge guide wording (owner: guide author) | `floor-challenge-guide.md` floor 2 C3 says "Guests read that chair display", "The display says 3" and "The chair display follows the count". These still read as "the dolly's chair plate". **Recommendation:** a light wording pass ("the chair plate on the dolly"), not blocking |
| Asset guide (owner: guide author) | `floor-asset-guide.md` lines 202 (`chair_dolly.tscn`) and 277 (`Waiting` with `ChairCounter`) describe r3. **Recommendation:** update after the build: the dolly scene gains `CountPlate`, `CaptionTab` and `Caption`, and `ChairCounter` goes |
| Caption tab model | **Recommendation:** add it (a few minutes in `chair_dolly.blend`). If it is not built, ship the plate alone and rely on guards 2-5 |
| Mirror-display code now unused by any floor | `_counter_mirror_keys` and the inspect branch have no floor user after r4. **Recommendation:** keep them. They are generic and tested, and they stop typed values going into a mirror; removing them is churn with no gain |
| No pure "check chairs" use | With `ChairCounter` gone, every dolly use sets a chair out (or refuses at 0 loaded), and every chair use puts one back. C3 does not need a check, because each move logs `chairs = N`. **Recommendation:** accept |
| `interactions_visual_only` | removed (2026-12-29): every Floor 2 action works again: badges, forms, the chair dolly, the badge reader and the typed guest monitor |
| R10 camera distance (open, user) | still open from r3; the new plate is the largest and nearest of the four homes |

## r3 fix round (approved within revision 3, built)

The room-critic scored the built r3 at 4.1, with **R2 focal point at 3** (required). The blue rug and the clutter on the right (chairs, lamp, dolly) pull the eye from Ana's counter, and nothing on the counter's left answers the forms cabinet on its right. No challenge prop changes count or position.

### 1. R2: frame the counter with a matching pair of lamps (recommended)

The waiting zone's single front lamp becomes a **matched pair of floor lamps at the counter's back corners**. They stand on either side of Ana, symmetric about the centre line (decor kit: a lamp "frames a focal point"). That puts a tall piece to the counter's left to balance the cabinet. It also takes one tall piece off the busy right side, which settles the dolly-lamp spacing note too.

| Change | Node | Scene | Local (in `Reception`, origin (0, 0, -2.0), scale 1.5) | World centre; footprint | Turn | Collision |
| --- | --- | --- | --- | --- | --- | --- |
| add | `Reception/LampLeft` | `floor_lamp.tscn`, shade `surface_material_override/2` → the floor's `paper_warm` (as the waiting lamp had) | (-1.7, 0, -0.6) | (-2.55, 0, -2.9); x -2.83 to -2.27, z -3.18 to -2.62; 2.11 m tall | 0° | yes |
| add | `Reception/LampRight` | same | (1.7, 0, -0.6) | (2.55, 0, -2.9); x 2.27 to 2.83, z -3.18 to -2.62; 2.11 m tall | 0° | yes |
| remove | `Waiting/FloorLamp` | - | was (0.6, 0, 1.6) | was (5.15, 0, 1.4) | - | - |

Clearances:

- Each lamp is 0.20 m behind the counter's back (z -2.42) and 1.84 m from Ana's chair (x ±0.43).
- The right lamp is 0.06 m clear of the rug edge (x 2.89); the left lamp is 0.56 m from the reader (x -3.23) and 0.42 m from the bush planter's x (-2.41, which ends at z -4.05).
- Staff still reach the back of the counter round either lamp: there is 0.87 m between each lamp and the back planter line (z -4.05).
- In the camera view, each lamp hides floor only to about 1.2 m behind it (z -4.1). That is clear of the ladder (z -4.57) and the cabinet (z from -4.10, x 1.425 to 2.175, which the right lamp does not overlap in x). Both lamps sit outside the floor board's x (±2.15) and project onto the wainscot.
- **Result:** the counter is framed left and right by matching tall lamps on the centre line, with Ana and the guest monitor between them.

**Option rejected: moving the arrow lane onto x 0.** The lift is in the left wall, so the lane must cross the room from x -5.8 whatever happens. A lane on the centre line from the front would run through the shell's RUN console (x ±0.34, z 1.78 to 2.42). The last three arrows already run up x 0 to the counter.

### 2. Cheap critic notes taken

- **Front-row axis on RUN.** The coat stand, the tour sign and the dolly move from z 2.6 to RUN's own z, **2.1**, so the front row shares one axis through the RUN button. Only z changes; the local values are world/1.5 in each group:

  | Node | New world centre | Footprint |
  | --- | --- | --- |
  | `Arrivals` (group) | (-4.75, 0, 2.1) | coat stand z 1.8 to 2.4 |
  | `TourPoint` (group) | (1.6, 0, 2.1) | sign z 1.8 to 2.4 |
  | `Waiting/ChairDolly` | local (0, 0, 2.0667), world (4.25, 0, 2.1) | z 1.5 to 2.7 |

  - The coat stand stays 0.10 m forward of the lift landing's front (z 1.7) and outside its x (-5.2). It is 0.72 m from the arrow band and 0.10 m from the palm (which starts at z 2.5).
  - The sign is 0.885 m from RUN.
  - The dolly is **0.46 m** from the rug edge (z 1.04), which meets the critic's 0.45. With the front lamp gone, nothing sits between them. It keeps 1.75 m of open floor in front for the player.
- **Dolly loads at the start.** play2 confirms all six `Load` nodes show once the room is bound. The GLB's loads are visible by default, so the unbound preview shows them too. They read as one flat stack on the kraft deck. No scene change. If the critic still cannot pick them out, the environment-artist can turn the top of each folded chair's terracotta seat up, so the stack shows its colour bands (optional).

### Props-test changes (fix round)

| Check | Change |
| --- | --- |
| Counts | `floor_lamp` 1 → **2** |
| Removed nodes | add `Waiting/FloorLamp` |
| Positions | add `Reception/LampLeft` (-2.55, 0, -2.9) and `Reception/LampRight` (2.55, 0, -2.9); `Arrivals/CoatStand` (-4.75, 0, 2.1), `TourPoint/TourSign` (1.6, 0, 2.1), `Waiting/ChairDolly` (4.25, 0, 2.1) |
| New check | the two lamps are mirror images about x 0 (same z, x opposite within 0.01) |
| New check | the dolly's collision box is at least 0.45 m from the rug edge (z 1.04) |
| Unchanged | every challenge prop's count and position, `interactive_objects` (14 paths) and the leg-room checks |

## r3 counter swap (the user's request, built)

**The user (2026-12-27):** the counter read as two desks pushed together with a monitor on top, and the badge on the counter was hard to reach. The floor is also visual-only for now (`interactions_visual_only = true` on the root: props highlight, E does nothing), while the counters move to typed values.

| Change | Node | Local (in `Reception`, scale 1.5) | World |
| --- | --- | --- | --- |
| replace `DeskLeft`, `DeskRight` (`registration_desk`, with overrides) | `Reception/Counter`, `reception_counter.tscn`: one continuous 3.20 × 0.605 × 0.56 piece with the floor's finishes baked in (no overrides); collision 3.20 × 0.60 × 0.56 at y 0.30 | (0, 0, 0) | x -2.4 to 2.4, z -2.42 to -1.58 (same footprint) |
| move to the front edge, evenly spaced at 0.6 native | `BadgeTray` | (-1.2, 0.6, 0.125) | (-1.8, 0.90, -1.8125) |
| | `BadgeToken`, at the front lip | (-0.6, 0.6, 0.17) | (-0.9, 0.90, -1.745) |
| | `GuestCounter` | (0, 0.6, 0.12) | (0, 0.90, -1.82) |
| | `FormToken`, at the front lip | (0.6, 0.6, 0.17) | (0.9, 0.90, -1.745) |
| | `FormTray` | (1.2, 0.6, 0.125) | (1.8, 0.90, -1.8125) |

Every piece's front edge is now at native z 0.27, against the top's front edge (0.275). The order is unchanged. The front panels split the counter front at the midpoints between pieces with 0.01 gaps: holders 0.685 wide (offset ∓0.0475 so they reach the ends), the others 0.59, all at counter-local z 0.29. The two supplies' panels are now 0.59 wide instead of 0.30, so the badges and forms are easier to pick. Ana's chair (z from -3.27), the laptop on the back strip and the two counter lamps (z -3.18 to -2.62) clear the counter as before. The props test expects `registration_desk` 0 and `reception_counter` 1, the new positions, and allows the counter to touch its five panels.

## Story (r4)

**ByteWorks' front desk in the morning rush: guests from floor 1 step out of the lift and follow the blue floor arrows, because the company sign keeps flickering (a step ladder and toolbox wait under it for the after-lunch repair), past the check-in board and its badge reader to a bright white counter where Ana sits behind the guest monitor, with badges on a stand to her left and visitor forms in an in-tray to her right, while Facilities' chair dolly waits by the waiting rug, its handle plate counting the chairs it has set out, to take three chairs up to a meeting, and the tour group gathers on the waiting rug.**

Every changing value has exactly one home that shows it, and reassigning a variable replaces what that home shows:

- guests: the guest monitor;
- badges: the badge stand's count plate;
- forms: the form in-tray's count plate;
- chairs: **(r4)** the count plate on Facilities' chair dolly, under its "SET OUT" tab (it shows the chairs set out on the rug; r3's chair display at the head of the rug is gone).

The player builds each value physically (badges on hooks, forms in slots, chairs on the rug), and the home shows only the newest value. Nothing else in the room shows a number.

**Accent colour:** lobby blue #668db0 (the theme's `theme_trim`), three times: the floor arrows, the counter's front panels and the rug. r3 adds no blue.

### How the room tells "The Morning Rush" (r3)

| Lore beat (`floor-challenge-guide.md`, Floor 2) | In the room |
| --- | --- |
| Guests signed in on floor 1 come up to the real front desk | the lift is the only way in; the arrows start 1.0 m inside it and end at the counter; **new:** a coat stand at the landing for the arriving tour group |
| The company sign flickers; maintenance says "after lunch" | `Flicker` on `CompanySign`; a step ladder with a yellow repair tag and a toolbox under the sign (r2) |
| Arrivals follow the arrows past the check-in board and the badge reader | **r3:** the reader now stands at the board's right foot, so board and reader are one check-in post on the way |
| Ana runs the floor | **r3:** she is centred behind the guest monitor, the counter's focal point |
| C1: a tour group of three arrives after two guests | the guest monitor on the centre of the counter; the coat stand at the landing and the waiting rug are where the group lands (the r3 "TOURS MEET HERE" chalkboard was removed in the r4 follow-up) |
| C2: the tour group needs badges, "four in the tray, not one plus four" | **r3:** a four-hook badge stand with an endless badge supply beside it, both on the counter front |
| C3: Facilities borrowed three of six chairs for a meeting upstairs | **r3:** a Facilities chair dolly, tagged "FACILITIES", parked at the front of the rug. Its folded chairs come off onto the rug and three go back on for the meeting |
| C4: visitor forms pile up through the rush | **r3:** a visitor-form in-tray with five slots and an endless form pad beside it; the forms cabinet behind it is where finished forms go (r2) |

## Challenge walkthrough (r3)

Each step as the player does it, with the object and the code path it uses. The positions are in "Layout".

| Challenge | Step | Object | Code path | Starting state |
| --- | --- | --- | --- | --- |
| obstacle | follow the floor markings while the sign flickers | `CompanySign` (`Flicker`); `FloorMarkings/Arrow1`-`10` | none | flickering; arrows always on |
| C1 `guests = 2`, then `5` | use the monitor twice, then three more times | `Reception/GuestCounter` (sign-in monitor "GUESTS") | existing: a named counter steps +1 on use | "0" |
| C2 `badges = 1`, then `4` | see "C2 badges" | `Reception/BadgeToken` (endless), `Reception/BadgeTray` (`badge_stand_4`), `CheckIn/BadgeReader` | existing token and tray code (no change) | stand empty, plate "0" |
| C3 `chairs = 6`, then `3` | see "C3 chairs" | `Waiting/ChairDolly`, `Waiting/VisitorChair1`-`6`, `Waiting/ChairCounter` | **new code** (see "Code needed") | dolly loaded with 6 folded chairs, rug empty, display "0" |
| C4 `forms = 0`, `2`, `5` | see "C4 forms" | `Reception/FormToken` (endless), `Reception/FormTray` (`form_tray`) | existing token and tray code (no change) | in-tray empty, plate "0" |
| RUN | press after each step | `RoomShellLounge/RunConsole` (the shell's) | existing | - |

### How the existing code reads the counter (checked in `features/world/scripts/concepts/room_concept_actions.gd`)

- A slot's object id is its node name in snake case (`room_object_finder.gd`).
- A node whose id contains "token" is a **token**, and one whose id contains "tray" is a **tray**. The kind is the text before `_token` or `_tray`, and the variable is the plural of the kind. So:
  - `BadgeToken` and `BadgeTray` drive `badges`, with no change;
  - `FormToken` and `FormTray` drive `forms`, with no change.
- A token with the meta `endless_supply = true` never runs out. Each placement adds a copy at the tray's next `DropSpot<N>` (`_add_copy_to_tray`); past the last spot the copies stack.
- The tray's `CountPlate/Text` shows the count (`_apply_value_display`).
- Using a tray empty-handed **checks** it and records `<var> = N`. Using it empty-handed when it holds tokens takes the last one back. Using the supply while holding a token returns it (handled by `is_object_aimable`, which lets the held token's supply be aimed at).

### C2 badges (no new code)

1. The player takes a badge from `BadgeToken` on the counter, next to the stand.
2. They use `BadgeTray`. The badge hangs on hook 1, the stand's plate shows 1, and the log reads `badges = 1`.
3. Ana: "make it four, not one plus four". The player adds three more, one per hook. The plate shows 4 and `badges = 4`.
4. A player who adds four gets 5 on the plate and Pip's wrong-answer line, "Count the tray: one stays, or four?" Taking one off (use the stand empty-handed, then the supply) fixes it.

### C4 forms (no new code)

1. The player uses the empty `FormTray`: "Visitor Forms checked └── forms = 0". This is the `forms = 0` line.
2. They take a form from `FormToken` and put it in the tray, twice. Two forms stand in slots 1-2, the plate shows 2, and the log reads `forms = 1`, then `forms = 2`.
3. They add three more. Slots 1-5 are full, the plate shows 5, and the log reads `forms = 5`.
4. Ana's explain question: the plate showed 0, then 2, then 5, and only 5 is stored now.

### C3 chairs: the Facilities dolly (new code)

Six visitor chairs are delivered folded on Facilities' chair dolly, which is parked at the front of the waiting rug. The rug starts empty, and the chair display "C" shows 0.

1. **"Set six chairs out."**
   - The player uses the dolly six times.
   - Each use unfolds the top chair off the dolly onto the next free spot on the rug, with floor 1's set-down bounce.
   - The dolly's stack gets one chair lower.
   - The chair display shows 1, 2 … 6, and the log reads `chairs = 1` … `chairs = 6`.
   - After six, the dolly is empty and says "No chairs on the dolly".
2. **"Facilities borrowed three for a meeting upstairs."**
   - The player uses three chairs on the rug, one at a time.
   - Each folds back onto the dolly with floor 1's put-away lift.
   - The display shows 5, 4, 3, and the log reads `chairs = 3`.
   - Three folded chairs now sit on the dolly under its "FACILITIES" tag, ready to go up.
3. **Run.** `chairs = 3`. The display says 3, and the six is gone, which teaches reassignment.

The design keeps to the existing verbs (use, take, put back) and to floor 1's set-out and put-away code, which shows and hides spare chairs. What it adds is a visible home for the spares: the player sees where chairs come from and where the three went. The folded chairs are flat, stacked and strapped on a trolley, so they do not read as seats, and the display, the rug and the log all agree on 3 (see Decisions).

**Alternatives considered:**

- *A "chairs available" flip-board or peg rack.* It teaches assignment more literally, but it needs number tokens and a new "the tray holds a value" role, which is more new code, and it has no link to the lore.
- *Fold-and-stack chairs only, with no trolley.* Folded chairs leaning on a wall read as clutter, and their count competes with the display.
- **Recommended:** the dolly.

## Code needed (r3, built)

C1, C2 and C4 need no code. C3 needed two generic additions (no floor-specific ids). As built, the chair code lives in `features/world/scripts/concepts/room_chair_supply.gd`, called from `room_concept_actions.gd`; the return-to-supply fix for C2 and C4 is in `is_object_aimable` in `room_concept_actions.gd`. The design as specified:

1. **Spare store (the dolly).**
   - (a) Add `PropRole.SPARE_STORE`.
   - (b) In `_classify_prop`, before the other checks: `id_lower.contains("dolly") or scene_file == "chair_dolly.tscn"` → `SPARE_STORE`.
   - (c) In `_register_role_concept`, append the id to a new `_spare_stores: Array[StringName]`. It registers no concept.
   - (d) In `use_object`, the `SPARE_STORE` branch calls a new `_use_spare_store(id)`:
     - if `_find_free_spare()` returns a chair, it runs the same set-out path as `_use_chair_supply`'s "set out" branch: `INCREMENT` the chairs group, mark the chair counted, `_set_spare_shown(true)`, `_animate_set_down`;
     - otherwise it shows "No chairs on the dolly" (or "Step back to make room" if a spare is blocked by the player).
     - Move the shared tail of `_use_chair_supply` (display update, record step, signals) into one helper that both call.
   - (e) Add `_refresh_spare_stores()`. With `loaded = _spare_prop_ids.size() - number of counted spares`, it sets each store's descendants named `Load1`…`LoadN` visible when `N <= loaded`. Call it at the end of `bind_room_slots`, `_use_chair_supply`, `_use_spare_store` and `reset_room_objects`.
   - Using a set-out chair stays floor 1's put-away; every chair on floor 2 is a spare, so every set-out chair can go back.
2. **Mirrored display.**
   - When a `COUNTER_DISPLAY` registers, store `mirror_key = _pluralize_kind(_extract_kind_prefix(id, "counter"))`. For `chair_counter` this is `chairs`.
   - If `_concept_registry.has_concept_key(mirror_key)` at use time, `_use_counter_display` inspects instead of stepping: "Chair Display checked └── chairs = N".
   - After each chair change, set the `Text` of every counter whose mirror key is the group key. On reset, set it to "0".
   - Floor 2's `guest_counter` maps to `guests`. No `guests` key exists on floor 2, so C1 keeps stepping. Floor 1's counter is `numeric_counter`, so floor 1 is unaffected.
3. **Tests**, in `features/world/tests/unit/test_room_concept_actions.gd`:
   - the dolly sets out the next free spare and increments `chairs`;
   - using a set-out chair decrements it;
   - `Load1`-`6` visibility follows the hidden spares, through a reset;
   - the dolly refuses at 0 loaded;
   - a mirrored `chair_counter` shows the group value and does not step;
   - a non-mirrored named counter still steps.

**Fallback if the code is not approved:**

- The dolly becomes decor with three loads shown.
- `VisitorChair1` becomes a non-spare chair, with `VisitorChair2`-`6` as spares, exactly floor 1's mechanic: use chair 1 to set chairs out, and use a set-out spare to put it away.
- `ChairCounter` keeps its stepping behaviour. It is then not linked to the chairs, which is weaker for C3.

## Sources

| Guide | What it asks for |
| --- | --- |
| `floor-asset-guide.md`, floor 2 row (line 47) | theme "brighter white and blue"; ENV-01, FUR-01 (desk and counter), FUR-02 (visitor and office chairs), SEC-01 (badge reader), PRP-01 (badges), UI-01 (board), UI-02 (counter displays). Material variant: a cleaner, brighter counter finish |
| `floor-asset-guide.md`, "Flickering lights" | floor 2's `Flicker` drops `Decor/CompanySign/Text` from amber to dull amber on an 8 s loop |
| `floor-challenge-guide.md`, "Lore: ByteWorks badges" | visitors get a badge at registration; readers decide who passes |
| `floor-challenge-guide.md`, Floor 2 | Objective: keep visitor counts current. Concept: reassignment. Props: visitor counter, badge reader, reception board. Obstacle: a flickering sign; follow the floor markings. Story "The Morning Rush" and Ana's rule "a counter isn't a diary" |
| C1-C4 | guests 2 then 5; badges 1 then 4 ("not one plus four"); chairs 6 then 3 (Facilities borrowed three); forms 0, 2, 5 |
| `floor_01_guest_area.md`, "Revision 14 amendment: straight hand-out counter" | pieces side by side along the counter front, each with its own front selection panel; holders with their endless supplies beside them |
| `interior-style-guide.md` | R1-R10, decor kit, 4 or more on every rule |

## Room measurements

From `tools/world/measure_room.gd -- 2` and `measure_objects.gd` (2026-12-27). Metres; +Y up, -Z the back wall, +Z toward the camera.

| Feature | Where |
| --- | --- |
| Floor and usable area | floor x -7.15 to 7.15, z -5.25 to 4.45, tile top y 0.008; usable x -6.7 to 6.7, z -4.95 to 4.45 |
| Entrance | the lift in the left wall, opening z 0.1 to 1.7 (the only door). The player spawns at (-6.2, 0, 0.5) |
| Left wall windows | z -1.3 to -0.5 and z 2.8 to 3.6 |
| Right wall | glass wall z -3.85 to 3.45 on a 1.0 m base |
| Back wall | wainscot face z -5.05; pilaster feet x ±2.85 to ±3.35 (to z -4.93) |
| Back-wall decor | floor board x -2.15 to 2.15, y 1.73 to 4.28; company sign y 4.72 to 5.28 (the obstacle); banner x -6.2 to -3.8; clock x -5.36 to -4.64; emblem at (4.92, 3, -5.07) |
| Planters | back left: fern x -6.84 to -5.95, bowl -5.23 to -4.36, bush -3.56 to -2.41, all z -4.94 to -4.05. Back right: snake x 2.67 to 3.21 (z to -4.43), bush 5.04 to 5.95, fig 5.66 to 6.69. Right run x 5.65 to 6.72, z -4.06 to 4.03. Left: snake x -6.78 to -6.42, z -0.48 to -0.12; palm x -6.84 to -5.18, z 2.50 to 4.19 |
| Living wall | x -6.87 to -6.62, z -5.02 to -2.80 |
| RUN console | the shell's, x -0.34 to 0.34, z 1.78 to 2.42 |
| Camera | (0, 18.99, 9.9), pitched 60° down, fov 40° |

### Object sizes (r3)

Native sizes; "In room" is at the group scale 1.5 unless stated.

| Model | Native w × h × d | In room | Notes |
| --- | --- | --- | --- |
| `registration_desk` **(r3)** | 1.60 × 0.61 × 0.56 | 2.40 × 0.91 × 0.84 | top y 0.602; front +Z (face z 0.28); collision 1.6 × 0.6 × 0.56 at y 0.3; materials `wood_warm`, `kraft_body`, `cloth_sage`, `wood_ink_trim`, `ink_outline` |
| `guest_monitor` | 0.56 × 0.43 × 0.30 | 0.84 × 0.65 × 0.45 | no collision |
| `badge_stand` (floor 1) | 0.48 × 0.205 × 0.292 | 0.72 × 0.31 × 0.44 | `DropSpot1`-`3`, `CountPlate` |
| `badge_stand_4` **(r3, built)** | 0.63 × 0.205 × 0.292 | 0.95 × 0.31 × 0.44 | `DropSpot1`-`4`, `CountPlate`; see "Object scenes" |
| `badge_token` | 0.13 × 0.02 × 0.20 | 0.20 × 0.03 × 0.30 | |
| `form_tray` **(r3, built)** | 0.607 × 0.2415 × 0.287 (widened) | 0.91 × 0.36 × 0.43 | `DropSpot1`-`5`, `CountPlate`; see "Object scenes" |
| `form_token` **(r3, built)** | 0.143 × 0.0085 × 0.203 | 0.21 × 0.01 × 0.30 | model only |
| `chair_dolly` **(r3, built)** | 0.600 × 0.950 × 0.798 | 0.90 × 1.43 × 1.20 | `Load1`-`Load6`; collision 0.60 × 0.95 × 0.80 |
| `visitor_chair` | 0.48 × 0.79 × 0.50 | 0.72 × 1.18 × 0.75 | backrest -Z; `wood_warm`, `cloth_terracotta` |
| `office_chair`, `laptop` | 0.57 × 0.80 × 0.52; 0.37 × 0.24 × 0.29 | 0.86 × 1.21 × 0.78; 0.56 × 0.37 × 0.43 | Ana's |
| `badge_reader` | 0.30 × 0.95 × 0.30 | 0.44 × 1.43 × 0.44 | panel +Z |
| `display_board` | 1.22 × 1.86 × 0.52 | 1.83 × 2.80 × 0.78 | |
| `numeric_counter` | 0.58 × 0.38 × 0.22 | 0.86 × 0.56 × 0.32 | the chair display |
| `low_table`, `rug`, `floor_lamp` | 0.92 × 0.31 × 0.52; 2.72 × 0.025 × 1.82; 0.38 × 1.41 × 0.38 | 1.38 × 0.46 × 0.78; 4.07 × 0.04 × 2.72; 0.56 × 2.11 × 0.56 | |
| `coat_stand` **(r3)** | 0.40 × 1.25 × 0.40 | 0.60 × 1.88 × 0.60 | collision 0.24 × 1.25 × 0.24 |
| `welcome_sign` | 0.50 × 0.85 × 0.40 | 0.75 × 1.28 × 0.60 | face +Z, painted arrow +X, `Title` label |
| `refreshment_station` | 1.20 × 0.95 × 0.40 | at 1.25: 1.50 × 1.19 × 0.50 | r2 |
| `filing_cabinet`, `toolbox`, `step_ladder` | 0.50 × 1.12 × 0.57; 0.40 × 0.30 × 0.21; 0.35 × 0.99 × 0.46 | 0.75 × 1.68 × 0.85; 0.60 × 0.44 × 0.32; 0.53 × 1.49 × 0.70 | r2 |

## Top-down plan (r3)

One character is 0.25 m (pieces rounded to whole cells; the real gaps are in "Routes and clearances"). Back wall at the top, camera at the bottom; `:` outlines the zones (zone 4 is two boxes: the rug area and its front strip).

```text
####################FFFFFFFFFFFFFFFFF#####################  z -5.25
#pppp   ppp   ppppp:HH::::::::::::XXX::pp:SSSSSS:pppppp  #  z -5.00
#pppp   ppp   ppppp HHttt         XXX :pp SSSSSS pppppp  #  z -4.75
#pppp   ppp   ppppp HH            XXX ::         pppppp  #  z -4.50
#pppp   ppp   ppppp               XXX ::         pppppp  #  z -4.25
#v                :                   ::          :pppp  #  z -4.00
#v                :                   ::          :pppp  g  z -3.75
#v                :                   ::          :pppp  g  z -3.50
#v                :        ooo        ::          :pppp  g  z -3.25
#v                :        AAA        ::~~~LLLLL~~~pppp  g  z -3.00
#     ::::::::::  :        AAA        ::~~~LcccL~~~pppp  g  z -2.75
#     BBBBBBBB :  :DDDDDDDDDDDDDDDDDDD::~~~LLLLL~~~pppp  g  z -2.50
#     BBBBBBBB :  :DDDDDDDDDDDDDDDDDDD::~~~~~~~~~~~pppp  g  z -2.25
#     BBBBBBBBRR  :DbbbDkDDnnnDDqDTTTD::~~~~~~~~~~~pppp  g  z -2.00
#     ::::::::::  :DDDDDDDDnnnDDDDDDDD::~~VVV~~VVV~pppp  g  z -1.75
#                 ::::::::::::::::::::::~~VVV~~VVV~pppp  g  z -1.50
w                                      :~~~~~~~~~~~pppp  g  z -1.25
w                           ^^         :~~VVV~~VVV~pppp  g  z -1.00
w                           ^^         :~~VVV~~VVV~pppp  g  z -0.75
#pp                                    :~~~~~~~~~~~pppp  g  z -0.50
#pp                                    :~~~~~~~~~~~pppp  g  z -0.25
E                           ^^         :~~VVV~~VVV~pppp  g  z +0.00
E :::::::::                            :~~VVV~~VVV~pppp  g  z +0.25
E :       :                            :~~~~~~~~~~~pppp  g  z +0.50
E : >>  >>:>> >> >> >>  >>  ^^         :~~~~~~~~~~~pppp  g  z +0.75
E :       :                            :        **:pppp  g  z +1.00
E :       :                            :        **:pppp  g  z +1.25
E :       :                            :::::::::**:pppp  g  z +1.50
# :       :                UUU   ::::::::::::::::::pppp  g  z +1.75
# :       :                UUU   :          ZZZ   :pppp  g  z +2.00
# :     YYY                UUU   :MMM       ZZZ   :pppp  g  z +2.25
#pppppppYYY                      :MMM       ZZZ   :pppp  g  z +2.50
wpppppppYYY                      :MMM       ZZZ   :pppp  g  z +2.75
wppppppp                         :::::::::::ZZZ::::pppp  g  z +3.00
wppppppp                                           pppp  g  z +3.25
#ppppppp                                           pppp  #  z +3.50
#ppppppp                                           pppp  #  z +3.75
#ppppppp                                                 #  z +4.00
==========================================================  z +4.25
```

| Mark | Meaning |
| --- | --- |
| `#` `=` `E` `w` `g` `F` `p` `v` | walls, front edge, lift, windows, glass wall, floor board (sign above), planters, living wall |
| `>` `^` `U` | floor arrows (obstacle path); RUN console |
| Zone 1 `Y` **(r3)** | coat stand at the lift landing |
| Zone 2 `B` `R` | check-in board; badge reader **(r3: moved here)** |
| Zone 3 `D` | two `registration_desk`s, one straight counter, white with blue panels **(r3)** |
| Zone 3 `b` `k` `n` `q` `T` **(r3)** | on the counter front, left to right: badge stand (4 hooks), endless badge, guest monitor, endless form pad, form in-tray |
| Zone 3 `A` `o` | Ana, centred **(r3)**, and her chair; laptop on the desk's back strip |
| Zone 3 `X` `H` `t` | forms cabinet **(r3: moved to x 1.8, behind the in-tray)**; step ladder and toolbox (r2) |
| Zone 4 `~` `L` `c` `V` `*` | rug; table with the chair display "C"; six chair spots in two columns facing -X **(r3)**, hidden until set out; lamp |
| Zone 4 `Z` `M` `S` **(r3)** | Facilities chair dolly; "TOURS MEET HERE" sign (removed in the r4 follow-up); coffee station (r2) |

## Zones (r3)

| Zone | Job | Anchor | Contents | Footprint |
| --- | --- | --- | --- | --- |
| 1 Arrival | step out of the lift and pick up the blue path | lift and first arrows | arrows; coat stand at the landing's front | x -6.75 to -4.35, z 0.2 to 3.05 |
| 2 Check-in | the guide's reception board and the reader on the way in | `CheckIn/DisplayBoard` "VISITOR CHECK-IN" | board, badge reader at its right foot | x -5.7 to -3.1, z -2.65 to -1.45 |
| 3 Front desk | the focal point: Ana, the guest monitor, badges (C2) and forms (C4) | the straight white counter on the centre line | counter, Ana with chair and laptop, the five front pieces; on the back wall the forms cabinet (right) and the ladder and toolbox (left) | x -2.55 to 2.55, z -5.0 to -1.25 |
| 4 Waiting and tours | C3, and where the tour group waits | the blue rug | rug, six chair spots, table with the chair display, lamp, chair dolly, ~~tour sign~~ (removed in the r4 follow-up), coffee station | x 2.7 to 5.65, z -5.0 to 1.75, plus the front strip x 1.1 to 5.65, z 1.75 to 3.35 |

Gaps between groups: check-in (reader x -3.23) to the counter (x -2.4) 0.83 m, which meets the critic's 0.65; counter (x 2.4) to the rug (x 2.89) 0.49 m; RUN (x 0.34) to the dolly (x 3.8) 3.46 m now the tour sign is gone.

## Layout (r3)

Every group is scaled 1.5 unless stated. Group positions are world positions; children are local to the group (multiply by 1.5 for world offsets). World centres are on a 0.05 m grid except where native footprints set them.

### Removed (r3)

| Node | Why |
| --- | --- |
| `Reception/FormCounter` (+ `Caption` "F") | the form in-tray's count plate replaces it (one home for `forms`) |
| `Reception/BadgeTrayLabel` | the badge stand's count plate replaces the letter |
| `Reception/BadgeTray` as a stretched `paper_tray` | replaced by `badge_stand_4` under the **same name** (the id `badge_tray` keeps the code reading it as the badge tray) |
| `Reception/DeskLeft`, `DeskRight` as `office_desk` | replaced by `registration_desk` under the same names |
| `Reception/BadgeReader` | moved to `CheckIn/BadgeReader` |
| `CheckIn/BadgeTable` and `BadgeToken1`-`5` | replaced by the endless `Reception/BadgeToken` beside the stand |
| `Waiting/LoanNotice` | it stood on a chair spot; the dolly's "FACILITIES" tag tells the borrowed-chairs story; the sign was reused as the tour sign, which the r4 follow-up removed |
| `TourPoint/TourSign` **(r4 follow-up)** | the user asked for no tour signs on floor 2; the tour group's story is carried by C1, C2, the coat stand and the waiting rug |

### Reception (r3)

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local position | World centre; footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Reception` (0, 0, -2.0) | `DeskLeft`, `DeskRight` | `registration_desk.tscn`, white and blue (see Finishes) | FUR-01 | one straight 4.8 m reception counter, the focal point; joined flush at x 0 | (-0.8, 0, 0), (0.8, 0, 0) | x -2.4 to 0 and 0 to 2.4; z -2.42 to -1.58; top y 0.903 | 0° | +Z | yes |
| | `BadgeTray` | `badge_stand_4.tscn` (built and placed), `metadata/object_label` "Badge Stand" | PRP-01 holder | C2: badges hang here; plate shows `badges` | (-1.2, 0.602, 0.1) | (-1.8, 0.903, -1.85); x -2.27 to -1.33, z -2.07 to -1.63 | 0° | +Z | selection panel only |
| | `BadgeToken` | `badge_token.tscn`, `metadata/endless_supply` true, label "Badges" | PRP-01 | C2 supply, right of the stand | (-0.7, 0.6, 0.1) | (-1.05, 0.90, -1.85); x -1.15 to -0.95 | 0° | up | selection panel only |
| | `GuestCounter` | `guest_monitor.tscn` | UI-02 | C1 "GUESTS", on the centre line in front of Ana | (0, 0.602, 0.12) | (0, 0.903, -1.82); x -0.42 to 0.42, z -2.045 to -1.595; top y 1.55 | 0° | +Z | selection panel only |
| | `FormToken` | `form_token.tscn` (built and placed), `metadata/endless_supply` true, label "Visitor Forms Pad" | decor-prop (forms) | C4 supply, left of the in-tray | (0.7, 0.6, 0.1) | (1.05, 0.90, -1.85); x 0.94 to 1.16 | 0° | up | selection panel only |
| | `FormTray` | `form_tray.tscn` (built and placed), label "Visitor Forms" | UI-02 / forms holder | C4: forms stand in five slots; plate shows `forms` | (1.2, 0.6, 0.1) | (1.8, 0.90, -1.85); x 1.39 to 2.21, z -2.06 to -1.64 | 0° | +Z | selection panel only |
| | `ReceptionChair` | `office_chair.tscn` | FUR-02 | Ana's chair, behind the desk (the registration desk has no knee space) | (0, 0, -0.5667) | (0, 0, -2.85); z -3.27 to -2.49 | 0° | seat +Z | yes |
| | `ReceptionLaptop` | `laptop.tscn` | decor | Ana's laptop on the back strip, behind the monitor | (0, 0.602, -0.175) | (0, 0.903, -2.26) | 0° | screen toward Ana | no |
| `Ana` (root) | - | `ana.tscn`, scale 1.34 | - | the receptionist, centred | - | (0, 0.12, -2.8) | 0° | +Z | no |

**Side by side.** The native footprints on the counter top (x ±1.6) are:

| Piece | Native x |
| --- | --- |
| stand | -1.515 to -0.885 |
| badge | -0.765 to -0.635 |
| monitor | -0.28 to 0.28 |
| form pad | 0.625 to 0.775 |
| in-tray | 0.925 to 1.475 |

The gaps are 0.12, 0.355, 0.345 and 0.15. All five sit in the counter's front half (native z -0.05 to 0.27), so nothing stands in front of anything else. The back strip is left for Ana's laptop.

**Selection panels** (floor 1's pattern). Each piece gets a floor-owned `Body` (`StaticBody3D`) with one `FrontCollision` (`CollisionShape3D`), a thin box just in front of the counter's front face (native z 0.29 counter-local) and below its top. The five panels split the front into stretches with 0.01 gaps. Values are local to the piece:

| Piece | `FrontCollision` position | Box size | Front stretch (counter-local x) | Placed width |
| --- | --- | --- | --- | --- |
| `BadgeTray` | (-0.025, -0.32, 0.19) | 0.73 × 0.5 × 0.02 | -1.59 to -0.86 | 1.10 m |
| `BadgeToken` | (0, -0.32, 0.19) | 0.30 × 0.5 × 0.02 | -0.85 to -0.55 | 0.45 m |
| `GuestCounter` | (0, -0.32, 0.17) | 1.08 × 0.5 × 0.02 | -0.54 to 0.54 | 1.62 m |
| `FormToken` | (0, -0.32, 0.19) | 0.30 × 0.5 × 0.02 | 0.55 to 0.85 | 0.45 m |
| `FormTray` | (0.025, -0.32, 0.19) | 0.73 × 0.5 × 0.02 | 0.86 to 1.59 | 1.10 m |

The supplies are 0.45 m wide, a little wider than floor 1's 0.39. The panels touch the desk front by design (allowed overlaps in the test).

### Check-in (r3)

| Group (world origin) | Piece | Scene | Asset ID | Purpose | Local position | World centre; footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `CheckIn` (**-4.65**, 0, -2.0), was (-4.2, 0, -2.0) | `DisplayBoard` | `display_board.tscn`, `Text` "VISITOR\nCHECK-IN" | UI-01 | the reception board | (0, 0, 0) | x -5.565 to -3.735, z -2.45 to -1.67 | 0° | +Z | yes |
| | `BadgeReader` | `badge_reader.tscn` | SEC-01 | the reader at the board's right foot, passed on the way to the counter | (0.8, 0, 0.1) | (-3.45, 0, -1.85); x -3.67 to -3.23, z -2.07 to -1.63 | 0° | +Z | yes |

### Waiting and tours (r3)

| Group (world origin) | Piece | Scene | Asset ID | Purpose | Local position | World centre; footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Waiting` (4.25, 0, -1.0) | `Rug`, `WaitingTable`, `ChairCounter` (+ `Caption` "C") | unchanged | decor, UI-02 | anchor; the chair display (mirrors `chairs`, see "Code needed") | unchanged | rug x 2.89 to 5.61, z -3.04 to 1.04; display (4.25, 0.45, -2.65) | - | +Z | as r2 |
| | `VisitorChair1`-`3` | `visitor_chair.tscn`, **`metadata/spare_prop` true, `visible` false**, label "Visitor Chairs" | FUR-02 | chair spots, column by the glass | (0.5, 0, -0.4), (0.5, 0, 0.2), (0.5, 0, 0.8) | x 5.0; z -1.6, -0.7, 0.2; each x 4.66 to 5.41 | -90° | -X | yes (off while hidden) |
| | `VisitorChair4`-`6` **(new)** | same | FUR-02 | chair spots, inner column | (-0.3, 0, -0.4), (-0.3, 0, 0.2), (-0.3, 0, 0.8) | x 3.8; same z; each x 3.46 to 4.21 | -90° | -X | yes (off while hidden) |
| | ~~`FloorLamp`~~ **(removed in the r3 fix round; see "r3 fix round")** | unchanged scene | decor | rug's front-right corner | **(0.6, 0, 1.6)**, was (0.4, 0, 1.6) | (5.15, 0, 1.4); x 4.87 to 5.43 | 0° | - | yes |
| | `ChairDolly` **(new)** | `chair_dolly.tscn` (built and placed), label "Facilities Dolly" | FUR-02 spare store | C3: holds the folded spares; `Load1`-`6` show the hidden chairs | (0, 0, 2.0667) (fix round; was 2.4) | (4.25, 0, 2.1); x 3.8 to 4.7, z 1.5 to 2.7 | 0° | stack and tag on +Z, handle on -Z | yes |
| `Arrivals` (-4.75, 0, 2.1) (fix round; was z 2.6) **(new)** | `CoatStand` | `coat_stand.tscn` | decor | the tour group's coats at the lift landing | (0, 0, 0) | x -5.05 to -4.45, z 1.8 to 2.4 | 0° | - | yes |
| `Refreshments` (4.15, 0, -4.7), scale 1.25 | `RefreshmentStation` | unchanged (r2) | decor | coffee for the waiting guests | (0, 0, 0) | x 3.40 to 4.90, z -4.95 to -4.45 | 0° | +Z | yes |

### Back wall (r2, cabinet moved in r3)

| Group (world origin) | Piece | Scene | Purpose | World centre; footprint | Collision |
| --- | --- | --- | --- | --- | --- |
| `BackOffice` (**1.8**, 0, -4.545), was (1.35, 0, -4.545) | `FormsCabinet` | `filing_cabinet.tscn`, white and cool grey | where finished forms go, centred behind the in-tray (x 1.8) | x 1.425 to 2.175, z -4.95 to -4.10 | yes |
| `SignRepair` (-2.0, 0, -4.6) | `StepLadder` (as built: local (0, 0, 0.02)) and `Toolbox` (local (0.5, 0, -0.1)) | `step_ladder.tscn`, `toolbox.tscn` | the after-lunch repair of the sign | ladder (-2.0, 0, -4.57), x -2.27 to -1.73, z -4.92 to -4.22; toolbox (-1.25, 0, -4.75) | ladder yes; toolbox no |

### Unchanged

`FloorMarkings/Arrow1`-`10` (scale 1, floor blue); `Flicker`; the shell's `RunConsole`.

### `interactive_objects` (r3)

`Props/Reception/GuestCounter`, `Props/Reception/BadgeTray`, `Props/Reception/BadgeToken`, `Props/Reception/FormTray`, `Props/Reception/FormToken`, `Props/CheckIn/BadgeReader`, `Props/Waiting/ChairDolly`, `Props/Waiting/VisitorChair1` to `VisitorChair6`, `Props/Waiting/ChairCounter`. That is 14 paths (the binder adds the shell's `RunConsole` as a 15th slot). The ids are `guest_counter`, `badge_tray`, `badge_token`, `form_tray`, `form_token`, `badge_reader`, `chair_dolly`, `visitor_chair_1`-`_6` and `chair_counter`.

### Counted things (r3)

- **Chairs:** six `visitor_chair` spots, all hidden spares at the start. The rug shows exactly the chairs set out, which is the value of `chairs`. The dolly's folded chairs are flat and strapped, not seats. Ana's `office_chair` is behind the counter. No other seat.
- **Badges:** one endless `badge_token` (a supply, never the answer) and one four-hook stand. No other card, tag or lanyard. The ladder's yellow tag is not a white ID card on a clip.
- **Forms:** one endless `form_token` and one five-slot in-tray. No other loose paper; the cabinet is closed.
- **Displays:** the guest monitor, the stand's plate, the in-tray's plate and the chair display, one per variable. The dolly tag has no numerals.

## Routes and clearances (r3)

| Check | Result |
| --- | --- |
| Lift | landing x -6.7 to -5.2, z 0.1 to 1.7 clear; coat stand 0.6 m in front of it (z from 2.3), 0.13 m from the palm planter (x -5.18) |
| Arrow path | open; the last arrow tip (z -0.88) is 0.70 m from the counter front (z -1.58), where the player stands to use the front pieces |
| Front of the counter | open from z -1.58 to 1.78 (RUN) across x -2.4 to 2.4: 3.36 m deep |
| Check-in to counter | reader (x -3.23) to the desk end (x -2.4) 0.83 m; board to the desk 1.335 m; arrows to the reader front (z -1.63) 2.35 m |
| Behind the counter | Ana's chair (z -3.27) to the cabinet (z -4.10) 0.83 m and to the ladder (z -4.22) 0.95 m; staff come round the left end (0.83 m) or the right end (0.49 m to the rug, over the walkable rug) |
| Chairs | inner column fronts (x 3.46) to the rug edge (x 2.89) 0.57 m; outer column fronts (x 4.66) to the inner column backs (x 4.21) 0.45 m (leg room); outer backs to the planter run (x 5.65) 0.24 m; back row (z -1.85) to the table (z -2.26) 0.41 m |
| Dolly | 0.46 m in front of the rug (z 1.04 to 1.5); no lamp beside it (the waiting lamp moved to the counter in the fix round); 1.75 m of open floor in front for the player; 0.95 m to the planter run |
| Front row | coat stand, RUN and dolly on RUN's axis, z 2.1; coat stand to RUN 4.11 m, RUN to dolly 3.46 m (tour sign removed, r4 follow-up) |
| Usable area | every collision box inside x -6.7 to 6.7, z -4.95 to 4.45 |
| Sight lines | Ana's head sits above the guest monitor in the camera view (checked in `f2_r3_mock_cam.png`; the monitor's top hides her chin). Every front piece faces the camera on the counter top at y 0.90. The chair display (z -2.65) is clear over the back chairs (1.18 m at z -1.6). The dolly's stack faces the camera with the handle behind it. The floor board, sign, banner, clock and emblem stay clear |
| Clear floor | the open floor in front of the counter and the arrow band stay clear: well over a third of the room |

## Finishes (r3)

| Piece | Material | Becomes | Why |
| --- | --- | --- | --- |
| `DeskLeft`, `DeskRight` (`registration_desk`) | `wood_warm` | `counter_white` #eef1f5 (roughness 0.9) | the guide's brighter counter finish |
| | `kraft_body` | **`paint_lobby_blue_upright` #8cbcef** (new, roughness 0.9; tuned in the build from the brief's #a8c8e6, which rendered grey-blue #80909d; #8cbcef renders #6987a3, between the rug's shaded #547494 and lit #7aa0c8) | front panels; accent 2. The r2 #668db0 rendered #354c61 on upright faces (critic: too dark), so the upright blue is lifted. The set-dresser checks in a render that the panels read as the same blue as the rug and arrows, and tunes it if needed |
| | `cloth_sage` | `paint_cool_grey` #aab4bf | the end panels; sage is not in this floor's theme |
| `Rug`, `Arrow1`-`10` | as r2 | `paint_lobby_blue_floor` #3a5672 | accents 3 and 1 |
| ~~`FloorLamp`~~ (removed in the fix round), `LampLeft`, `LampRight` (fix round), `RefreshmentStation` | shade (lamps), `paint_sage_accent` (station) | `paper_warm` | |
| `FormsCabinet` | as r2 | `counter_white` and `paint_cool_grey` | |
| `badge_stand_4`, `form_tray`, `form_token`, `chair_dolly`, `CoatStand`, `TourSign` | unchanged | - | art-direction materials (warm wood, brass, kraft, cream, chalk green, teal deep, terracotta) |

The `office_desk` overrides of r2 go away with the office desks.

## Style check (r3)

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones, one job each, each with an anchor; zone 4 now includes the front strip with the dolly and tour sign | 5 |
| R2 Focal point | one straight white counter centred under the floor board; Ana and the guest monitor on the centre line; badges left, forms right, mirrored (holders at ±1.8 m, supplies at ±1.05 m); the cabinet and ladder frame it from behind | 5 |
| R3 Alignment | the five front pieces share one line (z -1.85); the cabinet shares the in-tray's x 1.8; two chair columns on a 0.9 m pitch; the front row on RUN's axis, z 2.1; the counter lamps mirror each other about x 0; the loan notice is gone (critic note) | 5 |
| R4 Groupings | each holder has its supply beside it; the board has its reader; the rug has chairs, table, lamp and dolly; the coat stand is at the landing | 5 |
| R5 Clearance | check-in 0.83 m from the counter (critic fix); 0.45 m leg room between the chair columns; the front row is 0.88 m or more apart; the outer column is 0.24 m from the planter run (see Decisions) | 4 |
| R6 Balance | the front third now carries the coat stand (left), RUN (centre), tour sign (centre-right) and dolly (right) (critic fix); tall pieces are spread: board, coat stand, counter with Ana, cabinet, ladder, lamp | 4 |
| R7 Restraint | front desk 3 decor (laptop, cabinet, ladder with toolbox); waiting 3 (lamp, station, tour sign); no paper or badge look-alikes; front floor clear | 5 |
| R8 Palette | blue three times, with the upright blue lifted to read as one blue; white counter, cool grey ends, warm wood and cream decor | 5 |
| R9 Storytelling | a front desk mid-rush: badges on hooks, forms in an in-tray, a Facilities dolly taking chairs upstairs, a tour sign, a broken sign with a ladder | 5 |
| R10 Readability | all four homes and their plates face the camera on open tops; Ana is visible above the monitor; the board, banner, clock, emblem and sign are clear. The count plates are small (floor 1 size), so the critic should check them at the chosen camera distance | 4 |

## Missing (r3)

### Models (environment-artist)

| Model | Need | Purpose | Native size | Materials | Silhouette | Anchors | Object scene (set-dresser) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `badge_stand_4.glb` | **essential** for C2's "four in the tray" (fallback: floor 1's three-hook stand, where the 4th badge stacks on hook 1) | the badge holder on the counter | 0.63 × 0.205 × 0.292 (floor 1's stand widened by one hook) | as `badge_stand`: `wood_warm`, `kraft_body`, `kraft_dark`, `cloth_teal_deep`, `brass`, `ink_outline` | floor 1's stand with **four** brass hooks at x -0.225, -0.075, 0.075, 0.225, same height and tilt | `badge_stand_4_drop_1`-`4` at (x, 0.108, 0.05) | `badge_stand_4.tscn`: `Model`; `DropSpot1`-`4` with floor 1's transform (45° about X, y 0.1085, z 0.0505); `CountPlate` (`registration_counter.tscn`, scale 0.5, at (0, 0.27, -0.12)); no collision (the floor adds the panel). Build it from `badge_stand.blend` |
| `form_tray.glb` | **essential** (C4) | visitor-form in-tray: forms pile up visibly, one per slot | 0.55 × 0.24 × 0.28 | `wood_warm` base, `wood_ink_trim` edges, `brass` wire dividers, `kraft_body` back panel, `paper_warm` front label strip, `ink_outline` | a low wooden base (0.04) with six slim brass dividers making **five slots** at 0.10 pitch, leaning back 20°; a kraft back panel 0.20 tall for the count plate; a cream front strip printed "VISITOR FORMS" (no numerals). Reads as a desk sorter, not a chair, badge stand or tray of loose paper | `form_tray_drop_1`-`5` at x -0.2, -0.1, 0, 0.1, 0.2, y 0.045, z 0.0 (each slot's floor centre) | `form_tray.tscn` (**built**): `Model`; `DropSpot1`-`5` copied from the built GLB's anchors `form_tray_drop_1`-`5_anchor`, not the brief's -110°: origins x -0.181489, -0.081489, 0.018511, 0.118511, 0.218511, y 0.137943, z -0.032061 (the sheet centre), with the artist's basis, columns X (-0.866, 0, -0.5), Y (-0.470, 0.342, 0.814), Z (0.171, 0.940, -0.296) (in the .tscn, rows `-0.866026, -0.469846, 0.17101, 0, 0.34202, 0.939693, -0.5, 0.813798, -0.296198`). `_snap_token_into_tray` and `_add_copy_to_tray` copy the spot transform straight onto the form, so five forms stand in the five slots (checked in a played render); `CountPlate` (`registration_counter.tscn`, scale 0.5, at (0, 0.26, -0.12)); no collision |
| `form_token.glb` | **essential** (C4) | one visitor form, the endless supply and each copy placed in the in-tray | 0.14 × 0.006 × 0.20, lying flat, portrait along Z | `paper_warm` sheet, `kraft_dark` header band, `ink_outline` ruled lines and edge | a portrait form with a header band at the +Z end, four ink lines and a folded corner; **no clip, no teal band**, larger than a badge, so it cannot be mistaken for one | origin at the sheet's bottom centre | `form_token.tscn`: `Model` only (the floor adds `Body/FrontCollision` and `metadata/endless_supply`) |
| `chair_dolly.glb` | **essential** for the recommended C3 (decor only under the fallback) | Facilities' platform dolly that holds the folded spare chairs | 0.60 × 0.95 × 0.80 | `kraft_body` deck, `rubber_dark` casters, `brass_dark` handle tube, `cloth_teal` strap, `wood_warm` and `cloth_terracotta` folded chairs (the visitor chair's colours), a `kraft_body` tag printed "FACILITIES" (no numerals), `ink_outline` | a low deck (top y 0.14) on four casters, a push handle rising to 0.95 at the -Z end, and **six folded visitor chairs as separate objects `Load1`-`Load6`**, each 0.46 × 0.045 × 0.66, stacked flat from y 0.14 in 0.045 steps (top 0.41). A teal strap crosses the stack. The stack's height shows how many chairs are on the dolly | none | `chair_dolly.tscn`: `Model` (keep `Load1`-`Load6` as named nodes; the code finds them by name); `Body/Collision` box 0.60 × 0.95 × 0.80 at y 0.475; front +Z |

### Materials

`paint_lobby_blue_upright` #8cbcef (new; the brief's #a8c8e6, tuned by render), plus `counter_white`, `paint_cool_grey`, `paint_lobby_blue_floor`, `paper_warm` (existing floor-owned).

### Object scenes (set-dresser, r3 built)

| Scene | From | Contents | Collision |
| --- | --- | --- | --- |
| `badge_stand_4.tscn` | `badge_stand_4.glb` (0.63 × 0.205 × 0.292) | `Model`; `DropSpot1`-`4` at x -0.225, -0.075, 0.075, 0.225, y 0.1085, z 0.0505, 45° about X (floor 1's pattern, on the GLB's anchors); `CountPlate` (`registration_counter.tscn`, scale 0.5, at (0, 0.27, -0.12)) | none (the floor adds `Body/FrontCollision`) |
| `form_tray.tscn` | `form_tray.glb` (0.607 × 0.2415 × 0.287) | `Model`; `DropSpot1`-`5` on the GLB's anchors (see the `form_tray` row above); `CountPlate` (scale 0.5, at (0, 0.26, -0.12)) | none |
| `form_token.tscn` | `form_token.glb` (0.143 × 0.0085 × 0.203) | `Model` only; the floor adds `Body/FrontCollision` and `endless_supply` | none |
| `chair_dolly.tscn` | `chair_dolly.glb` (0.600 × 0.950 × 0.798) | `Model`, with the GLB's `Load1`-`Load6` nodes kept by name | `Body/Collision` 0.60 × 0.95 × 0.80 at y 0.475 |
| `step_ladder.tscn` (r2), `welcome_sign.tscn`, `coat_stand.tscn`, `refreshment_station.tscn`, `filing_cabinet.tscn`, `toolbox.tscn`, `registration_desk.tscn` | existing scenes, reused | `TourSign` overrides `Title` (text "TOURS\nMEET HERE", `pixel_size` 0.00058 so "MEET HERE" fits the 0.44 face at 0.40 m) | as their scenes |

The widened in-tray (0.607 native, 0.91 placed) spans counter-local x 0.8965 to 1.5035; its `FrontCollision` stretch (0.86 to 1.59) still covers it, and the form pad (0.6285 to 0.7715) keeps a 0.125 gap.

## Props test (r3)

Changes to `features/world/tests/unit/objects/test_floor_02_props.gd`:

| Check | r3 change |
| --- | --- |
| Counts | `office_desk` 2 → 0; `registration_desk` 0 → 2; `paper_tray` 1 → 0; `badge_stand_4` 1 (or `badge_stand` 1 until it is built); `badge_token` 5 → 1; `form_token` 1; `form_tray` 1; `numeric_counter` 2 → 1; `visitor_chair` 3 → 6; `chair_dolly` 1; `low_table` 2 → 1; `welcome_sign` 1 (now the tour sign); `coat_stand` 1. Unchanged: `guest_monitor` 1, `badge_reader` 1, `display_board` 1, `office_chair` 1, `laptop` 1, `rug` 1, `floor_lamp` 1, `floor_arrow` 10, `refreshment_station` 1, `filing_cabinet` 1, `toolbox` 1, `step_ladder` 1, and 0 for `guest_armchair`, `paper_stack`, `file_folder`, `visitor_sheet`, `brochure_stand`, `cubicle_partition`, `cardboard_box` |
| Removed nodes | also: no `Reception/FormCounter`, `Reception/BadgeTrayLabel`, `CheckIn/BadgeTable`, `CheckIn/BadgeToken1`-`5`, `Waiting/LoanNotice`, `Reception/BadgeReader` |
| Ana | at (0, 0.12, -2.8); chair (0, 0, -2.85); laptop (0, 0.903, -2.26) |
| Positions | the five front pieces and the reader at the world centres in "Layout"; all five front pieces at the same z (-1.85, monitor -1.82) and y 0.90; `CheckIn` origin (-4.65, 0, -2.0); chairs 1-3 at x 5.0 and 4-6 at x 3.8, z -1.6, -0.7, 0.2, facing -X; `ChairDolly` (4.25, 0, 2.1); `TourPoint/TourSign` (1.6, 0, 2.1); `Arrivals/CoatStand` (-4.75, 0, 2.1) (fix round); `BackOffice` (1.8, 0, -4.545); lamp (5.15, 0, 1.4) |
| Side by side | the five front pieces' x ranges are disjoint, in the order stand, badge, monitor, pad, in-tray; each has `Body/FrontCollision`, and the five front stretches do not overlap |
| Holders | `BadgeTray` has `DropSpot1`-`4` (3 with the fallback stand) and `CountPlate`; `FormTray` has `DropSpot1`-`5` and `CountPlate`; `BadgeToken` and `FormToken` have `endless_supply` true |
| Chairs | all six have `spare_prop` true and start hidden; `ChairDolly` has `Load1`-`Load6` |
| Texts | drop "F" and "B"; keep "C", "GUESTS" and "VISITOR\nCHECK-IN"; `TourSign/Title` "TOURS\nMEET HERE"; the chair display `Text` "0"; no digits on any other label under `Props` except the display texts and the count plates |
| Wiring | `interactive_objects` holds exactly the 14 r3 paths (the binder adds the shell's RunConsole as a 15th slot at runtime) |
| Overlaps | allowed: `DeskLeft`+`DeskRight` (flush, touching only) and each desk with each `FrontCollision` panel on it; Ana's chair no longer overlaps a desk |
| Leg room | 0.45 m in front of each chair column (the outer column's front against the inner column's backs; the inner column against the rug edge) |

## Build list (r3)

1. **Environment-artist:** `badge_stand_4`, `form_tray`, `form_token`, `chair_dolly`, with briefs above.
2. **Gameplay-engineer** (after the user approves): the spare-store and mirrored-display code and its tests ("Code needed").
3. **Set-dresser:**
   - the reception, check-in, waiting, arrivals, tour and back-office changes in "Layout", the selection panels, `interactive_objects` and finishes;
   - the object scenes `badge_stand_4.tscn`, `form_tray.tscn`, `form_token.tscn`, `chair_dolly.tscn`;
   - update the props test.
4. **Pre-existing scene error (fixed in the r3 build):** `RoomShellLounge/WallCollision2` was a duplicate wall-collision instance with `OperationsManager` parented under it (from commit 368608c). `OperationsManager` now sits at the floor root at the same world transform, and `WallCollision2` is deleted; the shell's own `WallCollision` still stops the player at the left, right and front walls (checked by a walk script).

## Decisions and open questions (r3)

| Topic | Decision or question |
| --- | --- |
| Desk: registration desks, not office desks | The office desks read as staff desks with a high ledge, and their pieces sat on a narrow ledge. Two `registration_desk`s make floor 1's straight hand-out counter, so returning players know the system. Their low top puts every piece face-on at the front. Ana is centred behind the guest monitor. **Recommendation:** accept |
| C3 needs code (user approval) | The dolly needs about 60 lines plus tests ("Code needed"). **Recommendation:** approve; without it, use the fallback, where the chair display is not linked to the chairs |
| Folded chairs on the dolly and the count | At the end, the dolly holds three folded chairs while the rug holds three and the display says 3. They are flat, strapped and tagged "FACILITIES", the display and log both say 3, and Ana's line says the borrowed three "went up to the meeting room". **Recommendation:** accept; if playtests show counting six, hide the loads of chairs put away during C3 and show "ON LOAN" on the tag |
| Endless badge supply | It replaces the five separate badges. It stands beside the stand (the floor 1 lesson), never runs out (so emptying the supply is never the answer), and uses the existing endless code with DropSpots. Five separate tokens would also snap to DropSpots, but they would sit 3 m away on the check-in table. **Recommendation:** endless |
| Four-hook stand vs two stands | Two stands would split "four in the tray" across two homes and two plates. A floor-owned `DropSpot4` on the three-hook model would hang a badge on no hook. **Recommendation:** `badge_stand_4` |
| Form count plate replaces `FormCounter` | One home for `forms`, built by the player's own forms. **Recommendation:** accept; the numeric "F" counter goes |
| Badge reader tap | **Resolved (2026-12-27):** the user cut Ana's "tap each badge on the reader" line. The reader stays as check-in scenery (still a gate toggle in code, unused by any challenge); linking badges to readers belongs to floors 9-10 |
| Upright blue | #a8c8e6 is an estimate. **Recommendation:** the set-dresser renders and tunes it so the panels match the rug and arrows |
| Ana and the monitor | In the mock-up the monitor's top hides her chin. **Recommendation:** accept, since her face reads; if the critic objects, move the monitor to native z 0.2 (still within the desk's front edge) |
| Chair column at 0.24 m from the planter run | Below the 0.3 m guide for walls; the planter run is not a wall, and r2's chairs stood at 0.39 m. **Recommendation:** accept; the alternative is narrowing leg room below 0.45 |
| C3 starts with an empty rug | The rug shows no chairs until the player sets them out; the loaded dolly explains why. **Recommendation:** accept |
| Coffee cue (critic, optional) | Not taken: the station's urn and cups are in the model, and any added cup or napkin would be loose paper on a forms floor |
| Floor-checker doc warnings (r2) | Fixed here: the status line; the stale Hana notes (the asset guide no longer lists Hana); the step ladder is recorded as built at local z 0.02 (world z -4.57); the cabinet's built z -4.545 |
| R10 camera distance (open, user) | Still waiting on the user's choice between the overview camera and BLS-72's follow distance; the count plates are the smallest labels |
