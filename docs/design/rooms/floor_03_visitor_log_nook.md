# Floor 3: Visitor Log Nook, room layout

| Item | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_03_visitor_log_nook.tscn` |
| Room shell and lighting | `room_shell_arched.tscn` (`RoomShellArched`, board "FLOOR 3 · VISITOR LOG NOOK" / "COPYING VALUES", banner "LOBBY & ADMIN", lobby emblem at (4.92, 3, -5.07)), `lighting_afternoon.tscn` (`LightingAfternoon`, no lamp tint), `PreviewCamera` at (0, 18.99, 9.9) pitched -60° (keep all as is) |
| Theme | `features/world/resources/office/themes/floor_03_visitor_log_nook.tres` (walls sage cream #b1c0a3, tiles olive cream #898c71 / #767961, trim sage #779380) |
| Concept | **(r5)** "The Copy Point": one office photocopier with a three-bin sorter (QUEUE, LOG, CARDS) stands on the centre line under the floor board and copies all three counts; the sign-in kiosk in front of it is wired to it by a floor cable. (r0-r3: "Live and copy", one log desk with a LIVE and a COPY display) |
| Status | **Revision 6: Proposed** (2026-12-30; see "Revision 6"). Everything from "Revision 5 fix round" down is the approved, built room and stays as history. **Revision 5 fix round, approved by the user 2026-12-28, built 2026-12-28** (see its "Build notes") (muted tops on all three desks, coworker looks as listed; seated clerks with their own workstations added the same day; see "Revision 5 fix round"). Before that: **revision 5, built 2026-12-27** (approved by the user the same day with the designer's recommendations; see "Revision 5" and its "Build notes"; sections marked **(r5)** win over everything below them). Before that: **revision 4, built 2026-12-27** (approved by the user the same day; see "Revision 4"). Built without the optional desk phone; the variable names come from the holders (`visitors`, `cards`, `guests`) and the queue uses badges on hooks, as recommended. Before that: revision 3, built: revision 1 plus two planters and a clearer desk top (see "Revision 3" at the end). The rest of revision 2 stays proposed, and the tables below still describe it. Revision 1 scored 4.2 (R1 5, R2 4, R3 4, R4 4, R5 5, R6 4, R7 4, R8 4, R9 4, R10 4); the critic and the user found the room on the sparse side, so revision 2 adds planters and a coat stand and folds in the critic's polish (see "Revision 2" at the end). Revision 0 was approved and built with the designer's recommendations (fixed "LIVE" and "COPY" captions, three blank uncounted sign-in cards, no floor arrows, cream-seated chairs, a real low blocking collision on the spill, the overview camera); revision 1 answered the room-critic's 3.8 (R5, R6) |
| Test path | `features/world/tests/unit/objects/test_floor_03_props.gd` (r5 checklist, see "Props test (r5)"; r6 changes in "Props test (r6)") |
| Revision 6 (2026-12-30) | **"The Visitor Corner". Proposed.** User request: "create another kiosk for visitors. maybe an area for visitors only." C4's `visitors` gets its own home: a self-service visitor kiosk (a second `sign_in_kiosk`, titled VISITORS) with an endless stack of visitor stickers (`visitor_token`) on a small unstaffed desk, on its own rug in the front-left corner by the lift, beside the waiting chairs. It is cabled to the copier like the staff kiosk. The staff sign-in desk keeps C1 (`signed`). How the LOG bin reaches the new kiosk on C4 is left to the gameplay-engineer (see "Revision 6, open questions"). Sections marked **(r6)** win over everything below them |
| Revision 4 (2026-12-27) | **"The Snapshot", playable nook. Approved and built 2026-12-27.** User request: "redesign floor 3 that matches with the lore." The typed LIVE/COPY pair and the three blank cards go. Three lore stations take their place, each set out the same way, side by side from the front: the **holder** that shows the live value, an **instant snapshot camera** that copies the value once onto its print, and the **endless supply**. The visitor log is on the log desk (C1 `signed`, C4 `visitors`), the card stock is by the records (C2 `stock`), and the waiting hooks are by the lift (C3 `queue`). Pip stands by RUN. Sections marked **(r4)** win over everything below them. See "Revision 4" |
| Revision 5 (2026-12-27) | **"The Copy Point". Approved and built 2026-12-27.** The user's decisions (2026-12-27): remove all three snapshot cameras; one office photocopier with a 3-bin sorter (option A) copies all three counts; guest sign-in becomes a digital kiosk wired to the copier (the user leaned toward it over a book); keep the card tray and fresh pack (C2) and the hooks and badges (C3) where they are, now holder plus supply. Also fixes the room-critic's r4 findings (3.8: R10 plate digits, R4 unmatched desks, R7 bare corners, R2 focus). See "Revision 5" |
| Revision 5 fix round (2026-12-28) | **Approved and built 2026-12-28.** Answers the room-critic's 3.7 on the r5 build (R2, R4 and R10 at 3) and the user's request of 2026-12-28: three unnamed coworkers staff the three desks, each seated and typing at their own chair and laptop, and every desk gets room around it. Lore cleanup applied to the challenge and asset guides. Sections marked **(r5 fix)** win over everything below them. See "Revision 5 fix round" |

## Revision 6 (proposed 2026-12-30): "The Visitor Corner"

**Why.** Today C1 (`signed = 4; copy = signed; signed = 6`) and C4 (`visitors = 7; intake = visitors; visitors = 9`) share one kiosk, `Props/LogDesk/VisitorTray`. It is named for visitors, but its `code_variable` is `{1: "signed"}`, and C4 only gets `visitors` from the name fallback. **The user (2026-12-30):** "create another kiosk for visitors. maybe an area for visitors only." So `visitors` gets its own home, in its own corner, apart from the staff sign-in desk.

**What does not change.** The staff sign-in desk with its kiosk and guest passes (C1), the card tray and fresh pack (C2), the hooks and badges (C3), the copier with its QUEUE, LOG and CARDS sheets, `CopyPaper`, the spill and wet-floor sign, the clerks and their chairs and laptops, the lift landing, Pip and RUN all stay exactly as built. Nothing already in the room moves.

**How it was checked.** Every position comes from `measure_room.gd` (the scene as it is now, including the editor's uncommitted `OperationsManager` and `CopyPaper`) and `measure_objects.gd`. The plan was mocked in memory with a scratch GDScript outside the repository: the new group, rug, desk, kiosk, stickers and cable added to the loaded scene, rendered from the `PreviewCamera` and from the top, with sizes from `Camera3D.unproject_position` at 1600 × 900. The mock set the new kiosk to 9 and the LOG sheet to 7 (the end of C4).

### Story (r6)

**Upstairs from reception, the sage nook keeps ByteWorks' visitor log. Booked guests sign in with a guest pass at the clerk's desk. Walk-in visitors step off the lift into their own corner, sit on the waiting chairs, and sign themselves in at the self-service visitor kiosk with a visitor sticker. Both kiosks are cabled to the photocopier under the floor board. One press on a sorter bin prints a count onto a sheet that keeps it.**

The accent is unchanged: **sage green** three times (queue rug, copier bins, filing cabinets). The visitor corner uses the station language and the muted base colours: a cream linen rug with ink trim, and a `paint_sage_dark` desk top. The visitor stickers are the yellow of `visitor_token` (see Decisions).

### Sources (r6)

| Guide | Requires | r6 |
| --- | --- | --- |
| Challenge guide, floor 3 | sign-in kiosk with guest passes; card tray with fresh pack; waiting hooks with badges; copier with three bins (QUEUE, LOG, CARDS); spill and wet-floor sign on the direct path to the sign-in desk; C1 `signed`/`copy`, C2 `stock`/`saved`, C3 `queue`/`snapshot`, C4 `visitors`/`intake` | all kept. Adds a second kiosk for C4's `visitors`. The guide rows change; see "Guide changes (r6, proposals)" |
| Asset guide, floor 3 row | `copier_sorter`, three `copy_sheet`s, three `registration_desk` stations, `sign_in_kiosk` + `guest_pass`, the decor kit | adds a second `sign_in_kiosk`, `visitor_token` (back on the floor), a fourth `registration_desk` and a fourth `rug` |
| Object scenes | `sign_in_kiosk` faces +Z with its tablet tilted 60° back; `Title` is a `Label3D` (overridable through Editable Children, as the copier captions are); `visitor_token` is a flat round peel-off sticker with a tick, face up, `Model` only | reused as is; no new model |

### Room measurements (r6)

Only what the visitor corner touches (world metres; the full room is in "Revision 5 fix round" and below):

| Feature | Bounds |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45 (front edge, camera side) |
| Lift opening (left wall) | z 0.10 to 1.70; landing kept clear x -6.85 to -5.35, z 0.0 to 1.85 |
| `OperationsManager` (uncommitted, on the landing) | x -6.62 to -5.76, z 0.30 to 0.70 |
| Coat stand | x -6.65 to -6.05, z -0.55 to 0.05 |
| Waiting chairs (facing +X) | x -6.56 to -5.81, z 1.89 to 2.61 and 2.69 to 3.41 |
| Front-left planter (shell group `Planters/CornerFrontLeft`) | x -6.54 to -5.85, z 3.50 to 4.19 |
| Left-front window and heater | window z 2.42 to 3.50; heater x -6.85 to -6.60, z 2.48 to 3.44 |
| Queue rug / queue desk | x -6.03 to -2.97, z -2.60 to -0.42 / x -5.70 to -3.30, z -1.67 to -0.83 |
| Spill (collision) / wet-floor sign | x -2.36 to -1.54, z -0.78 to 0.72 / x -2.17 to -1.73, z 0.38 to 0.83 |
| RUN console / Pip | x -0.34 to 0.34, z 1.78 to 2.42 / x 0.33 to 1.27, z 2.40 to 2.80 |
| Copier body front / bin panels front / existing floor cable | z -3.826 / z -3.606 / x 0, z -3.87 to -1.29 |
| `registration_desk` (native) | 1.600 × 0.612 × 0.560, top 0.606 |
| `sign_in_kiosk` (native) | 0.468 × 0.325 × 0.446, z -0.322 to 0.124; cable anchor (0, 0.02, -0.12) |
| `visitor_token` (native) | 0.139 × 0.020 × 0.139 |
| `rug` (native) | 2.716 × 0.025 × 1.816 |

The front-left strip between the landing, the waiting chairs and the spill (x -5.7 to -2.8, z 1.9 to 4.0) is bare tile today. It is the only free area next to the entrance.

### Where the corner goes (r6)

| | Front-left, by the lift (chosen) | Front-right, by the windows |
| --- | --- | --- |
| Lore | visitors step off the lift into their own corner; the waiting chairs already stand there | visitors cross the whole room, past RUN and Pip, to reach their kiosk; not "visitors only" |
| R9 / R1 | arrival zone at the entrance | far from the entrance |
| R6 | adds a low group to the heavier left side (the desk top is 0.73 m, the kiosk 1.22 m) | balances the empty front-right |
| C4 walk | about 11 m from the kiosk to the LOG bin, through the 0.94 m gap between the queue desk and the spill | about 8 m |
| Cable | L-shaped run hidden under the queue rug and desk for 2.2 m | crosses the walkway to the sign-in desk front |

**Front-left** wins on lore and R9. The mock shows the left side still reads balanced against the bright front-right windows, lamp and planter.

### Top-down plan (r6)

One character is 0.25 m; x runs from -7.0 (left) to 7.0; each row's z is on the right; the back wall is at the top. `:` outlines the four zones and the RUN spot. Generated from the r5 fix plan with the r6 pieces drawn in from the coordinates below.

```text
===bbbbbbbbbbb=====BBBBBBBBBBBBBBBBBBB=======mmmmmmm======   z -5.12
| :PPP:SSSSS:::::::::::::::::::::::::::: :xxxFFFFFFF:::  |   z -4.87
| :PPP SSSSS      ::     CCCCCCCC      : :xxxFFFFFFF  :  |   z -4.62
| :PPP            ::     qqCllCrr      : :xxxFFFFFFF  :  |   z -4.37
| :               ::     qqlllrrr      : :   FFFFFFF  :  |   z -4.12
w :            ccccccccccnnnnnnnn      : :-----HHHH-LLL  |   z -3.87
whh            c  ::     nnnnnnnn      : :-----HWWH-LLLhhw   z -3.62
whh            c  ::         c         : :-----HWWH--L-hhw   z -3.37
whh            c  ::         c         : :--TTTTTaTTT--hhw   z -3.12
whh            c  ::         c         : :--tttTaaaTTT-hhw   z -2.87
whh  ~~~~~~~~~~~~ ::         c         : :--ttttaaTfTT-  |   z -2.62
whh  ~~~~~HHHH~~~ ::         c         : :--tttTTTTfTT-  |   z -2.37
whh  LLL~~HWWH~~~ ::   -----HHH----    : :-------------  |   z -2.12
whh  LLL~~HHHH~~~ ::   -----HHHH---    : : ------------  |   z -1.87
whh  ~QQQQQaaQQQ~ ::   -----HWWH---    : ::::::::::::::  |   z -1.62
| :  ~ooooaaaQQQ~ ::   -----HHHH---    :             PPhhw   z -1.37
| :  ~ooooQQQggQ~ ::   -kkkkaaaDDD-PPP :            PPPhhw   z -1.12
| :  ~QQQQQQQQQQ~ :%%%%-kkkkaaaDDD-PPP :            PPPhhw   z -0.87
| :  ~~~~~~~~~~~~ :%%%%-DkkkDDDDDD-PPP :             PPhhw   z -0.62
| KKK~~~~~~~~~~~~::%%%%--DDDDDDDD--    :               hhw   z -0.37
| KKK::::::::::c:::%%%%------------    :               hhw   z -0.12
E >>>>>        c  :%%%%                :               hhw   z  0.13
E>>>>>>        c  :%!!%                :               hhw   z  0.38
E>>>>>>        c  :%!!%                :            LLLhhw   z  0.63
E>>>>>>        c  :: !                 :            LLLhhw   z  0.88
E>>>>>>        c  ::::::::::::::::::::::               h w   z  1.13
E>>>>>>        c  :     ::::::::::::                     |   z  1.38
E>>>>>>        c  :     :          :                     |   z  1.63
| :vvv------------:     :  RRRR    :                     |   z  1.88
| :vvv------------:     :  RRRR    :                     |   z  2.13
| :vvv--yyyyVVVV--:     :   RR     :                   hhw   z  2.38
whhvvv--yyyyVVsV--:     :      ii  :                   hhw   z  2.63
whhvvv--yyyyVVVV--:     :          :                   hhw   z  2.88
whhvvv------------:     ::::::::::::                   hhw   z  3.13
whhvvv------------:                                    h w   z  3.38
| :PPP------------:                                 PPP  |   z  3.63
| :PPP------------:                                 PPP  |   z  3.88
| :PPP:::::::::::::                                 PPP  |   z  4.13
|                                                        |   z  4.38
```

| Mark | Meaning |
| --- | --- |
| `=` `\|` `w` `h` | walls, windows, heater cabinets |
| `B` `b` `m` | floor board; banner and clock; lobby emblem |
| `E` `>` | lift; landing kept clear (the `OperationsManager` stands on it) |
| `~` `-` | sage rug (queue); cream rugs (sign-in, stock, **visitor corner**) |
| `W` `H` `a` | a seated, typing clerk in an `office_chair`; the clerk's `laptop` |
| `L` `P` `S` `K` `v` | floor lamp; `floor_planter`; archive shelf; coat stand; waiting chairs (facing +X, toward the visitor desk) |
| `Q` `o` `g` | queue desk; waiting hooks (`GuestTray`); badge supply (`GuestToken`) |
| `C` `q` `l` `r` `n` | copier; its QUEUE, LOG and CARDS bins; the caption ledge |
| `c` | floor cables where they show on open tile: the existing one (x 0) and **the new visitor run** (x -3.40, then along z -3.75 into the copier port; hidden under the queue rug and desk, the visitor rug and the copier ledge) |
| `D` `k` `p` | staff sign-in desk; staff kiosk (C1); guest passes |
| **`V` `y` `s`** | **visitor desk; visitor kiosk "VISITORS" (C4); visitor stickers** |
| `%` `!` | spill; wet-floor sign |
| `F` `x` `T` `t` `f` | filing cabinets; archive box; stock desk; card tray; fresh pack |
| `R` `i` | RUN console; Pip |

### Zones (r6)

| Zone | Job | Anchor | Contents |
| --- | --- | --- | --- |
| 1 Arrival and visitors (front left, new) | step off the lift, hang a coat, sit, sign yourself in as a visitor; **C4** | the cream visitor rug under the visitor desk | lift landing (clear); coat stand; the two waiting chairs (unchanged, now facing the visitor desk); rug, `VisitorDesk` with the visitor kiosk and the visitor stickers, no clerk (self-service); front-left planter |
| 2 Queue (left) | hang a waiting badge; C3 | the sage rug under the staffed queue desk | rug, queue desk with hooks and badges, queue clerk at his laptop and chair, floor lamp; archive shelf; back-left planter |
| 3 Copy point and sign-in (centre, focal) | sign booked guests in and copy every count; C1 and every copy step | the photocopier under the floor board | copier with the QUEUE, LOG and CARDS bins, copy paper, both cables' ends; cream rug, staff sign-in desk with kiosk and guest passes, sign-in clerk, planter; spill and sign |
| 4 Records and card stock (back right) | the cards are kept with the records; C2 | the sage filing cabinets | unchanged |
| RUN spot (front centre, a station on open floor) | run and check | the RUN console | Pip; the front-right lamp and planter close the corner |

Zone 1 used to be "Arrival and queue". The queue desk keeps its own rug and becomes zone 2; the waiting chairs now belong to the visitors. The coat stand sits on the 1/2 border, beside the lift.

### Layout (r6)

**Set-dresser** (floor scene only). Group origins are world positions; children are local to their group (the group is at scale 1.5, like the other stations, so the kiosk and its digit match the staff kiosk). Turns are about Y; 0° faces +Z, toward the camera.

| Group | Piece | Scene or model | Asset ID or "decor" | Purpose | Position | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Props/Visitors` (new `Node3D`) | group | - | - | the visitor corner | world **(-4.25, 0, 2.60)**, scale **1.5** | 0° | +Z | no |
| `Visitors` | `Rug` | `rug.tscn` | decor | zone anchor | local (0, 0, **0.2133**), scale **(0.70, 1, 0.75)**; `rug_body` surface 0 → `cloth_cream_linen`, surface 1 → `wood_ink_trim` (the floor's existing sub-resources), through Editable Children. World x -5.676 to -2.824, z 1.899 to 3.941 | 0° | - | no |
| `Visitors` | `VisitorDesk` | `registration_desk.tscn` | FUR-01, decor | the self-service counter | local (0, 0, 0), scale **0.8** (1.2 placed); `registration_desk_body` surface 2 → `paint_sage_dark`, like the other three desks. World x -5.21 to -3.29, z 2.264 to 2.936, top y 0.727 | 0° | +Z | yes (the scene's own) |
| `Visitors` | `VisitorTray` (see "open questions" for the name) | `sign_in_kiosk.tscn` | UI-02 variant | **C4 `visitors`**: tap a visitor sticker on it to sign a visitor in | local **(-0.32, 0.485, 0.10)**; world (-4.73, 0.7275, 2.75); x -5.081 to -4.379, z 2.267 to 2.936 (inside the desk top). `Title` text **"VISITORS"**, `pixel_size` **0.00168** (0.408 m wide native, inside the 0.42 header band; the 0.0021 of "SIGN IN" would make it 0.51). `metadata/object_label` "Visitor Kiosk"; `metadata/code_variable` `{4: "visitors"}` | 0° | +Z (tablet 60° back) | front panel only: `Body/FrontCollision`, `BoxShape3D_front_station`, at kiosk-local **(0, -0.20, 0.13)**: world centre (-4.73, 0.43, 2.945), x -5.075 to -4.385, front face z 2.96, just in front of the desk front (2.936) |
| `Visitors` | `VisitorToken` (see "open questions") | `visitor_token.tscn` | PRP-01 | endless visitor stickers for the kiosk | local **(0.38, 0.485, 0.0667)**; world (-3.68, 0.7275, 2.70); x -3.785 to -3.575. `metadata/endless_supply` true, `object_label` "Visitor Stickers" | 0° | up | front panel only: `Body/FrontCollision`, `BoxShape3D_front_station`, at token-local **(0, -0.20, 0.167)**: x -4.025 to -3.335, front face z 2.96. 0.36 m between the two panels |
| `Props/Cable` (existing) | `VisitorKioskRun` | `MeshInstance3D`, new `BoxMesh` (0.04, 0.015, 0.28), the existing cable material | decor | kiosk socket to the desk's back edge | world (-4.73, 0.735, 2.43) | - | - | no |
| `Props/Cable` | `VisitorDeskRun` | `BoxMesh` (1.37, 0.015, 0.04) | decor | along the desk top's back edge | world (-4.065, 0.735, 2.29): x -4.75 to -3.38 | - | - | no |
| `Props/Cable` | `VisitorDrop` | `BoxMesh` (0.04, 0.72, 0.02) | decor | down the desk's back at its right end | world (-3.40, 0.36, 2.25) | - | - | no |
| `Props/Cable` | `VisitorFloorRun` | `BoxMesh` (0.04, 0.015, 6.0) | decor | north along the floor | world (-3.40, 0.018, -0.75): z -3.75 to 2.25. Under the visitor rug, then 2.3 m on open tile, then under the queue rug and the queue desk's right end (z -2.60 to -0.42; checked in a close top render: hidden), then 1.15 m on open tile | - | - | no |
| `Props/Cable` | `VisitorBackRun` | `BoxMesh` (3.42, 0.015, 0.04) | decor | east into the copier | world (-1.71, 0.018, -3.75): x -3.42 to 0.0. Its last 1.04 m runs under the caption ledge and meets the existing `FloorRun` (x 0) 0.12 m in front of `copier_sorter_cable_port_anchor`, so both kiosks plug into the same port | - | - | no |
| floor root | `interactive_objects` | - | - | - | add `Props/Visitors/VisitorTray` and `Props/Visitors/VisitorToken` (12 paths with `CopyPaper`); the `LogDesk` paths change only if the gameplay-engineer renames them | - | - | - |

Unchanged on purpose: the waiting chairs (they already face +X, toward the new desk's left end, 0.60 m away), the coat stand, the front-left planter, the landing, the spill, and every C1-C3 prop. No clerk, chair or laptop at the visitor desk: it is self-service, and the empty staff side says so.

### Clearances and routes (r6)

- **Landing:** the rug's back edge (z 1.899) is 0.05 m in front of the landing (z ≤ 1.85) and 1.2 m from the `OperationsManager`. The desk is 0.41 m further in.
- **Corridor from the lift into the room:** 2.32 m of open tile between the queue rug (front z -0.42) and the visitor rug (back z 1.899); 1.43 m between the wet-floor sign (z ≤ 0.83) and the visitor desk's back (z 2.264). The spill still closes the direct line to the staff kiosk; the detour round its front is unchanged.
- **At the visitor desk:** 1.0 m of rug in front of the desk (z 2.936 to 3.941) and 1.51 m to the floor's front edge. The waiting chairs are 0.60 m from the desk's left end and 0.13 m from the rug; the rug is 0.17 m from the front-left planter. The desk's right end is 2.95 m from the RUN console.
- **C4 walk:** kiosk front (-4.73, 3.1) → east to x -2.8 → north through the 0.94 m gap between the queue desk's end and the spill → the LOG panel at (0, -3.6). About 11 m each way, all on open floor; the visitor cable is flat and has no collision.
- **Overlaps:** none, except the new rug under its desk, the cable under the two rugs, the queue desk's end and the copier's ledge, the kiosk and stickers on the desk, and the front panels in front of the desk.
- **Clear floor:** about 64 % (was 68 %; the new rug is 5.8 m² of 139 m²).

### Camera check (r6)

Rendered mock (`f3_r6_mock_cam.png`, `f3_r6_mock_top.png`, `f3_r6_mock_zoom_left.png`):

| Item | Screen position | Size |
| --- | --- | --- |
| Visitor kiosk digit | (496, 622) | em 28.9 px, about cap 20 (the staff kiosk's is em 26.7, cap 18.7) |
| "VISITORS" title | (496, 605) | em 10.4 px at `pixel_size` 0.00168 (SIGN IN is 12.0) |
| Visitor stickers | (566, 634) | a small yellow tick-sticker stack, clear of the kiosk |
| LOG sheet | (800, 273) | cap 22.2 px (unchanged) |

The visitor kiosk and the LOG sheet are both in the one fixed view, about 480 px apart, with nothing between them: the C4 comparison (9 on the kiosk, 7 on the sheet) reads at a glance. The player standing at the kiosk is below the camera ray to the screen (the ray is 2.7 m up where the player stands). The cable reads as a thin line from the visitor desk to the copier, square to the walls, parallel to the staff kiosk's cable.

### Guide changes (r6, proposals)

Proposals only; nothing in the guides is edited in this revision.

**`floor-challenge-guide.md`, floor 3:**

- **Props:** "A staffed sign-in desk with a kiosk and guest passes; a self-service visitor kiosk with visitor stickers in the visitor corner by the lift; a card tray with a fresh pack; waiting hooks with badges; a photocopier with three sorter bins (QUEUE, LOG, CARDS)."
- **Items and purpose** (names follow the recommended wiring; see open questions): "SignInTray, VisitorTray, CardTray, GuestTray (check_and_contain); SignInToken, VisitorToken, CardToken, GuestToken (removable, endless_supply); GuestCounter, VisitorCounter, CardCounter (check_only: each copies a count when pressed; the LOG sheet copies the sign-in kiosk in C1 and the visitor kiosk in C4); RunConsole (run_trigger)."
- **Obstacle:** unchanged (the spill guards the staff sign-in desk, not the visitor corner).
- **Story:** add one sentence after the kiosk sentence: "Walk-in visitors have their own corner by the lift, with a self-service visitor kiosk that is wired to the copier too."
- **C4:** story line: "Walk-in visitors sign themselves in at the visitor kiosk by the lift. The intake form needs the count as it stood at nine o'clock." Steps: "Tap seven visitor stickers on the visitor kiosk, press the LOG bin, then tap two more. Run and compare the visitor kiosk with the LOG sheet. Explain why intake stayed at seven."
- **C1:** "Tap four guest passes on the kiosk" becomes "on the sign-in kiosk at the clerk's desk" (one word of disambiguation; nothing else changes).

**`floor-asset-guide.md`, floor 3 row and the `LogDesk` table:** add the `Visitors` group (a second `sign_in_kiosk` titled VISITORS, `visitor_token` as the endless sticker supply, a fourth `registration_desk` at 1.2, a fourth `rug`, no clerk), and the visitor cable. In the object-scene counts, `sign_in_kiosk` becomes 2 and `visitor_token` 1.

### Props test (r6)

Update `test_floor_03_props.gd` (gameplay-engineer), after the wiring decision:

- **Counts:** `sign_in_kiosk.tscn` 2, `visitor_token.tscn` 1 (was 0), `registration_desk.tscn` 4, `rug.tscn` 4; `guest_pass.tscn` stays 1.
- **Positions:** `Props/Visitors` at (-4.25, 0, 2.60) × 1.5; the kiosk at world (-4.73, 0.7275, 2.75), the stickers at (-3.68, 0.7275, 2.70); the kiosk `Title` reads "VISITORS".
- **Geometry:** the visitor rug clear of the landing (z > 1.85) and the chairs; the kiosk inside the desk top; both front panels' front faces at z 2.96; the visitor kiosk and the LOG sheet both unproject inside the 1600 × 900 frame.
- **C4 run** (the existing `[4, …, 7, 9, {"visitors": 9, "intake": 7}]` row): tokens and tray become the new visitor pair; the C1 row moves to the renamed staff pair if option A is chosen.
- **Unchanged:** every C1-C3 check, the copier, cable and spill checks.

### Style check (r6)

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones plus the RUN spot; the new visitor corner has one job (visitors sign themselves in) and its own rug; the queue desk keeps its own rug; zones do not overlap (the coat stand sits on the 1/2 border) | 4 |
| R2 Focal point | the copier stays on the centre line with the largest digits (cap 22); the visitor desk is low, muted and at the front-left edge, out of every sight line to the copier | 4 |
| R3 Alignment | the new group is at 0°, on the 0.05 m grid at its origin; the desk, kiosk and stickers follow the stations' holder-left, supply-right order; the cable runs square to the walls | 4 |
| R4 Groupings | rug + desk + kiosk + supply, with the waiting chairs at its end and the planter at its corner: a waiting-and-sign-in group, like the other stations | 4 |
| R5 Clearance | the landing stays clear; 2.32 m corridor between the queue and visitor rugs; 1.0 m of rug in front of the desk; no walkway under 0.9 m (the 0.60 m chair gap is not a required route) | 4 |
| R6 Balance | the left side gains a low group (0.73 m desk, 1.22 m kiosk top); the front-right keeps its lamp, planter and bright windows, and Pip and RUN sit centre-right. Risk: a critic may find the left heavier | 4 (risk 3) |
| R7 Restraint | no new decor; zone 1 has coat stand, two chairs and the planter; about 64 % of the floor is clear; the stickers are the only round yellow items (nothing looks like a sticker, pass, card or badge) | 4 |
| R8 Palette | sage accent still three times; the new rug and desk use the base cream and dark sage-grey; the stickers add a small yellow, the real-world visitor-sticker colour (see Decisions) | 4 |
| R9 Storytelling | booked guests sign in with the clerk, walk-in visitors sign themselves in by the lift; both kiosks visibly cabled to the copier that keeps the log | 5 |
| R10 Readability | visitor kiosk digit cap about 20 px; the LOG sheet (cap 22) is in the same view; "VISITORS" is em 10.4 px, a little smaller than "SIGN IN" (12.0) | 4 |

Expected average: about **4.1**.

### Missing models (r6)

None. The corner reuses `sign_in_kiosk`, `visitor_token`, `registration_desk` and `rug`.

Optional, only if the user wants a physical "visitors only" boundary beyond the rug: **visitor rope stanchions** for the `environment-artist`. Purpose: two posts and a slack rope across the corner's open side. Size: posts 0.30 m base diameter × 0.95 m tall, rope 1.6 m between posts, sagging to 0.75 m. Materials: `brass` posts on a `wood_ink_trim` base, rope `cloth_sage` (it would be a fourth sage, so pick `cloth_cream_linen` instead to keep the accent at three). Silhouette: two slim posts with ball tops, a rope hanging in a shallow U. No `Label3D`. Not recommended: the rug, the kiosk title and the chairs already define the area, and a rope across the corridor would narrow the 2.32 m arrival path.

### Decisions and open questions (r6)

| Topic | Options | Recommendation |
| --- | --- | --- |
| **How C4's copy reaches the new kiosk** (gameplay-engineer; nothing is decided in the scene) | **A. The LOG sheet copies a different kiosk per challenge.** The visitor kiosk owns `visitors` (named `VisitorTray`, key `visitors` from its name, as today); the staff pair is renamed `SignInTray` / `SignInToken` (key `sign_ins`, `code_variable` `{1: "signed"}`). `VisitorCounter` keeps its name (key `visitors` by its name) and gets a per-challenge copy source, for example `metadata/copy_source = {1: "sign_in_tray"}`, read where `_counter_mirror_keys` is filled (`room_prop_setup.gd`) or in `_get_mirrored_snapshot`. A few lines and a test. No model change. **B. A fourth bin.** The LOG sheet is renamed `SignInCounter` (copies `sign_ins` for C1) and a new `VisitorCounter` sheet "VISITORS" copies `visitors` for C4. No logic change (the name convention does it), but it needs a four-bin `copier_sorter` model (about 1.48 native wide, 2.78 m placed, still under the 4.0 m board ledge), a fourth `copy_sheet`, a new caption, and the guide's "three sorter bins" story changes | **A.** It keeps the built copier, its captions (R10 was hard-won at 12 px) and the guide's three-bin story; the LOG bin is "the visitor log", fed by both kiosks, and the two cables into one port show it. B is the fallback if the engineer wants zero logic change and the user accepts a wider copier |
| Node names | under A as above; under B the kiosk names are the same, plus the two sheet names | decide together with the wiring; the layout's paths use the A names |
| Sticker or pass | `visitor_token` (yellow round tick-sticker) vs a second `guest_pass` stack | **`visitor_token`.** A second pass stack would look exactly like C1's supply; the sticker says "visitor" and differs in shape and colour. The cost is a small yellow, which r5 kept for the wet-floor sign; the stickers are 0.21 m and sit on the desk, far from the sign. If the critic flags R8, override `paper_highlight` on the sticker to `paper_warm` cream and keep the tick |
| C4's start value | the visitor kiosk starts at 0 (C1 used the staff kiosk) | tap seven stickers, copy, tap two more: the player acts every line, as on the other three challenges. No reset question (r5 noted there is no in-game reset; C4 no longer starts from C1's 6) |
| Kiosk title | "VISITORS" at 0.00168 vs "VISITOR" at 0.0019 | **"VISITORS"**: it is the variable's own word. "VISITOR" would read 12 px but no longer match `visitors` |
| Corner location | front-left by the lift vs front-right by the windows | **front-left** (see "Where the corner goes") |
| Cable | the L-shaped run vs no cable | **keep it**: "wired to the copier" is the lore that makes the LOG bin able to read the new kiosk. It hides under the kiosk, the desk's back, two rugs, the queue desk and the ledge for about 4.5 m of its 11.8 m; the visible parts are straight and square to the walls |
| `OperationsManager` | it stands on the landing in the uncommitted scene | not touched; it is 1.2 m from the new rug. If it is an NPC that walks, its `walk_area` should leave the visitor rug's front clear for the player at the kiosk |

## Revision 5 fix round (approved and built 2026-12-28)

**Why.** The room-critic scored the r5 build 3.7 (renders `f3_r5_build_cam.png`, `f3_r5_build_top.png`, `f3_r5_build_cam_digits.png`). R1, R3, R5, R6, R7, R8 and R9 are 4; three rules are 3:

- **R2:** the copier (about 90 px wide) loses to the bright orange sign-in desk in front of it (about 135 px), which has its own "6" and SIGN IN.
- **R4:** only the queue station reads as a group; the sign-in desk stands alone on bare tile and the stock desk floats in front of the cabinets.
- **R10:** the QUEUE, LOG and CARDS captions and the SIGN IN title are about 6 px; the kiosk and plate digits are 13-15 px.

**The user (2026-12-28)** also asked for three coworkers, one staffing each desk, made from the random coworker parts, and for every desk to have good space, with decor and planters free to move. After approving the round (muted tops on all three desks, the coworker looks as listed), the user asked that each clerk sit at their own desktop setup with the working (typing) animation, and that "snapshot" be reworded in the lore. Everything below is folded into one round. Counted props keep their roles, names, holder-left/supply-right order and side-by-side pickups.

**How it was checked.** Every position below comes from `measure_room.gd` and `measure_objects.gd`, plus scratch GDScript run outside the repository: a mock of this round applied in memory to the built scene, rendered from the `PreviewCamera` and from the top, with pixel sizes from `Camera3D.unproject_position`. Pixel sizes are at the overview camera (1600 × 900). "em" is the full font height; "cap" is 0.7 em, the same measure as the r5 build notes. The critic's "about 6 px" captions measure 5.2 px em and 3.6 px cap, so the critic's figures track em for text and roughly cap for digits.

### Story (r5 fix)

**Upstairs from reception, ByteWorks' quiet sage nook keeps the visitor log. Three clerks keep the desks, each typing at a laptop on their own counter. Guests step off the lift, hang their coat and sit, then hang a waiting badge on the hooks. They sign in by tapping a guest pass on the kiosk, which is wired along the floor to the photocopier under the floor board. One press on a sorter bin prints a count onto a sheet that keeps it.**

The accent is unchanged: **sage green** three times, from left to right: the queue rug, the copier's bins and the filing cabinets. The two new rugs and the desk tops use the floor's muted base colours (cream linen and dark sage-grey), not the accent. Yellow stays on the wet-floor sign only.

### Who changes what (r5 fix)

**Set-dresser** (floor scene only; no code). World positions unless "local" is stated; local positions are in the group's own units.

| # | Node | Change | Result (world) |
| --- | --- | --- | --- |
| S1 | `Props/CopyPoint` | scale **1.875** (was 1.5), origin **(0, 0, -4.30)** (was -4.65) | copier x -1.045 to 1.045, base back z -4.786 (0.26 off the wainscot), body front z -3.826, top y 1.633. The top's back edge (z -4.776) is 0.094 in front of the board ledge (z -5.07 to -4.87, y 1.44-1.75), so they cannot touch. At 1.875 the top would hit the ledge from any origin behind z -4.344, which is why the copier comes forward. Bin anchors at x -0.675 / 0 / 0.675, y 1.16, z -4.09 |
| S2 | `CopyPoint/GuestCounter`, `VisitorCounter`, `CardCounter` → `Body/FrontCollision` | position **(0, -0.25, 0.25)** (was (0, -0.25, 0.13)); shape unchanged; **do this together with the M1 model change** | three panels, each **0.6375 m wide** (0.34 × 1.875) and 0.94 m tall (y 0.23-1.16), side by side at a 0.675 m pitch with 0.0375 m between them; front face z -3.606, 0.02 in front of the new caption ledge, so the player stops before the ledge instead of walking into it |
| S3 | `Props/Cable` | `KioskRun` size (0.04, 0.015, **0.31**) at (-0.72, 0.918, **-1.11**); `DeskRun` at (-0.36, 0.918, **-1.245**); `Drop` at (0, 0.455, **-1.28**); `FloorRun` size (0.04, 0.015, **2.58**) at (0, 0.018, **-2.58**) | kiosk socket (-0.72, 0.93, -0.955) → along the desk's back edge, 0.0075 behind the clerk's laptop → down the back → floor z -1.29 to -3.87 → copier port (0, 0.056, -3.869). The floor run's first 0.91 m goes under the sign-in rug and the clerk's chair, so the cable reads as tucked under the rug |
| S4 | `Props/LogDesk` | origin **(0, 0, -0.85)** (was -1.25), **0.40 m toward the camera** | desk x -1.20 to 1.20, z -1.27 to -0.43; kiosk origin (-0.72, 0.90, -0.775); passes (0.72, 0.90, -0.70). 2.34 m between the desk back and the copier panels |
| S5 | `Props/LogDesk/Rug` (new, `rug.tscn`) | local (0, 0, **-0.175**), scale **(0.75, 1, 0.8)**; `rug_body` surface 0 → `cloth_cream_linen`, surface 1 → `wood_ink_trim` (both sub-resources already exist in the scene), through Editable Children on the instance and its `Model` | x -1.528 to 1.528, z -2.203 to -0.024: 0.33 m past each desk end, 0.41 in front and 0.93 behind, so the clerk's chair (back at -2.125) stands on it |
| S6 | `Props/Planters/SignInRight` (new, `floor_planter.tscn`, scale 1) | (1.95, 0, -0.85) | x 1.606-2.30, z -1.20 to -0.508: the plant at the desk's right end, 0.08 off the rug |
| S7 | `LogDesk/SignInDesk`, `Queue/QueueDesk`, `Stock/StockDesk` | `registration_desk_body` surface 2 (`wood_warm`, top and carcass) → new floor sub-resource **`paint_sage_dark` #66755a**, roughness 0.9; the kraft inset panels and sage end panel stay | all three desks keep matching but lose the bright orange; the copier becomes the lightest, highest-contrast object on the centre line. In the mock, `kraft_dark` #8e6438 still read orange under the afternoon light, and cream tops read as glare, so neither was used |
| S8 | `Props/Spill` | origin **(-1.95, 0, 0.0)** (was (-1.75, 0, -0.4)) | spill (visual) x -2.40 to -1.49, z -0.85 to 0.79; its collision x -2.36 to -1.54, z -0.78 to 0.72; sign x -2.175 to -1.725, z 0.375-0.825. Its right edge goes 0.04 under the sign-in rug's edge (spill at y ≤ 0.02, rug top 0.037), so there is no z-fighting. See "Spill and walkways" |
| S9 | `Queue/Rug` | local **(0, 0, -0.175)**, scale **(0.75, 1, 0.8)** (was (0, 0, -0.35), (0.9, 0.9, 1.0)); sage, unchanged | x -6.028 to -2.972, z -2.602 to -0.423; same size as the other two station rugs |
| S10 | `Queue/FloorLamp` | local **(-0.8, 0, -0.5)** (was (-0.9, 0, -1.0)) | (-5.70, 0, -2.0); x -5.98 to -5.42, z -2.28 to -1.72; on the rug at the desk's back-left corner |
| S11 | `Queue/ChairLeft`, `Queue/ChairRight` | **move** to a new `Props/Waiting` group (origin 0, scale 1); each turned **90° (faces +X)**, scale 1.5, at **(-6.15, 0, 2.25)** and **(-6.15, 0, 3.05)**; keep the `cloth_cream_linen` seat overrides | x -6.525 to -5.775, z 1.89-2.61 and 2.69-3.41: a waiting row along the front-left wall, 0.19 from the lift landing, 0.075 off the heater and 0.09 from the front-left planter. The camera ray to the lift call plate passes 0.86 m above the chair back |
| S12 | `Arrival/CoatStand` | **(-6.35, 0, -0.25)** (was (-6.2, 0, 2.65)) | x -6.65 to -6.05, z -0.55 to 0.05: beside the lift on its back side, 0.05 from the landing, 0.02 off the queue rug and clear of the left pilaster's foot (z ≤ -0.60) |
| S13 | `Props/Stock` | origin **(4.9, 0, -2.70)** (was (4.6, 0, -3.25)): **centred on the cabinet pair**, with the clerk's workstation between desk and cabinets | desk x 3.70-6.10, z -3.12 to -2.28; `CardTray` (4.18, 0.90, -2.625), `CardToken` (5.62, 0.90, -2.55); 0.98 m from the desk back to the cabinet fronts (z -4.10), filled by the chair (0.07 behind the desk, 0.125 in front of the cabinets); 0.50 to the right heater; the desk front is 0.93 from the right-wall planter |
| S14 | `Props/Stock/Rug` (new) | as S5: local (0, 0, -0.175), scale (0.75, 1, 0.8), cream linen and ink trim | x 3.372-6.428, z -4.052 to -1.873: it runs back to 0.048 short of the cabinet fronts, so desk, workstation and cabinets share one rug |
| S15 | `Props/Stock/FloorLamp` (new, `floor_lamp.tscn`, child scale 1 → 1.5 placed) | world **(6.10, 0, -3.70)** (local (0.8, 0, -0.6667)) | x 5.82-6.38, z -3.98 to -3.42; on the rug at the back-right corner; 0.31 from the chair, 0.30 behind the desk, 0.16 from the right cabinet, 0.22 off the heater; shade top 2.11, under the sconce (2.60) |
| S16 | `Queue/GuestTray/CountPlate`, `Stock/CardTray/CountPlate` | scale **1.0** (was 0.875), position **(0, 0.38, -0.16)** (was (0, 0.36, -0.16)) | plates 0.63 m wide, y 1.27-1.69; bottom 0.005 above the card tray and clear of the hooks; still behind every drop spot |
| S17 | `Props/Staff` (new, origin 0, scale 1) | three `random_coworker.tscn` instances, **seated and typing**, see "Desk staff" | one clerk at a workstation behind each desk |
| S18 | `ClerkChair` and `ClerkLaptop` (new) in each of `LogDesk`, `Queue` and `Stock` | `office_chair.tscn` at local **(0.12, 0, -0.5667)**, turned **0°** (the sitter faces +Z, toward the camera), `office_chair_seat` surface 2 (`cloth_teal`) → `cloth_cream_linen`; `laptop.tscn` at local **(0.12, 0.602, -0.10)**, turned 0° (screen and keys on -Z, toward the clerk; its cream lid back faces the camera). Ana's arrangement on floor 2, shifted to the free gap between holder and supply | see "Desk staff" for the world positions and clearances |

**Interactables-artist** (models and object scenes; this round needs no new model):

| # | Asset | Change |
| --- | --- | --- |
| M1 | `copier_sorter.blend` / `.glb` | Remove the three upright cream caption plates (0.32 × 0.074 at y 0.568). Add a **sloped caption ledge** across the front under the bins (native units, origin at the base centre): x -0.54 to 0.54. Its profile is a quad: top-back (z 0.235, y 0.600), top-front (z 0.348, y 0.535), bottom-front (z 0.348, y 0.515), bottom-back (z 0.235, y 0.480). So the top face slopes 30° from horizontal, **facing the camera** like the sheets. Material `paint_sage_accent`, `ink_outline` edges. On the sloped face, three inset `paper_warm` plates, each 0.33 wide × 0.11 along the slope, centred at x -0.36 / 0 / 0.36 and at (y 0.5675, z 0.2915), 0.002 proud. New empties `copier_sorter_caption_1`-`3_anchor` at (-0.36 / 0 / 0.36, 0.569, 0.2925). Bounds grow to z 0.348; `Body/Collision` stays 1.10 × 0.86 × 0.46 (the floor's bin panels cover the ledge, S2). No `Text`, no digits |
| M2 | `copy_sheet.tscn` | `Caption`: position **(0, -0.0484, 0.184)** (the caption anchor minus the bin anchor, plus 3 mm along the face normal), basis turned 60° back (the same as `Text`: rows (1, 0, 0), (0, 0.5, 0.866), (0, -0.866, 0.5)), `pixel_size` **0.0018** (was 0.0016), `font_size` 64. Font: a new `FontVariation` on Fredoka with `wght` 700 and **`wdth` 75** (condensed; the font has a 75-125 width axis). `modulate` ink #5a3217, `double_sided` false. The widest word, "QUEUE", is 2.73 em = 0.315 wide, which fits the 0.33 plate; at the default width it would be 0.38 and would not fit |
| M3 | `sign_in_kiosk.blend` / `.glb` / `.tscn` | **Tablet tilted 60° back so it faces the camera, with a header band for the title.** Base, pass slot, `DropSpot1`-`3` and `sign_in_kiosk_cable_anchor` stay as they are. Tablet: 0.46 wide (was 0.40) × 0.39 along its face, bottom-front edge at (y 0.12, z 0.02) and top-back edge at (y 0.315, z -0.318). Every part is behind the pass slot (z ≤ 0.02), so the camera ray to a pass never crosses the tablet. Bezel `paper_warm` 0.02; face `screen_dark`, split by a thin `brass` line into the screen (0.40 × 0.24, lower) and the header band (0.11, upper). Stem `wood_ink_trim` from the base back. Anchors: `sign_in_kiosk_screen_anchor` (0, 0.190, -0.101), `sign_in_kiosk_title_anchor` (0, 0.2775, -0.253). Scene: `CountPlate` at the screen anchor, basis 60° back; `Text` at (0, 0, 0.005), `pixel_size` **0.00234** (was 0.0022), `font_size` 128. `Title` 5 mm out from the title anchor, 60° back, `pixel_size` **0.0021** (was 0.0012), `font_size` 64, Fredoka `wght` 700 **`wdth` 75**, cream. "SIGN IN" is 3.07 em = 0.413 wide, inside the 0.42 band. Height drops from 0.48 to about 0.33 native, a 0.495 m kiosk on the desk; it still fits the desk (local back -0.268 against -0.28) and its 0.46 front panel |

The gameplay-engineer updates `test_floor_03_props.gd` for the moved nodes (see "Props test (r5 fix)").

### R10 sizes (r5 fix)

Measured with `unproject_position` on the planned positions (before → after):

| Text | Before | After | How |
| --- | --- | --- | --- |
| QUEUE / LOG / CARDS | em 5.2, cap 3.6 | **em 11.9, cap 8.4** (2.3×; about 13-14 px on the critic's scale) | M1 + M2: faces the camera, condensed, larger; the copier at 1.875 |
| SIGN IN | em 6.1, cap 4.3 | **em 12.0, cap 8.4** | M3 |
| sheet digits | cap 17.5 | **cap 22.2** | S1 |
| kiosk digit | cap 15.7 | **cap 18.7** | M3 (faces the camera, digit +6 %) |
| hooks and card plate digits | cap 15.7 | **cap 18.0** | S16 |

The four numbers a player compares are now 18-22 px cap, above the critic's 15 px on any scale. Captions cannot go much larger: each bin is 0.36 native wide, so "QUEUE" fills its plate at this size. Making them bigger would mean a wider copier (see Decisions).

### Focal point (r5 fix, R2)

Measured widths at the overview: **copier 114 px** (was 87). The sign-in desk is 142 px, as wide as before; it is nearer the camera, but it is now low and muted, and its seated clerk sits low behind it. The copier is the only cream-and-sage object on the centre line; it carries the three biggest digits in the room (22 px) and sits under "COPYING VALUES". The cable still runs straight to it. In the mock the eye goes board → copier → cable → kiosk.

- The sign-in clerk sits at x 0.18, behind the desk. Seated, she is about 0.35 m lower than standing; standing, her head was already 70 px below the copier's base on screen, so nothing overlaps the copier.
- **Three laptops, not monitors.** Each is 0.56 × 0.36 m placed, with a cream lid back toward the camera, no screen visible and no digits; each is smaller on screen than a count plate. The copier keeps the largest light mass and the biggest digits. In the mock (`f3_fix2_mock_cam.png`) the eye still goes board → copier.
- The planter at the desk's right end (screen x 910-917) is clear of the copier (x 743-857).
- The copier's top covers 3 px of the board ledge's bottom edge. The board face and both lines of text stay clear.

### Desk staff (r5 fix)

`random_coworker.tscn` placed as the menu stage places it (`menu_manager_stage.tscn`): a plain instance with no overrides on `Visual`. On this floor the instances carry fixed exports instead of the stage's screen-spot script, at the floor's character scale, **1.34**, the same as Pip and floor 2's Ana. Order under `Staff` matters: seeded looks are cast in tree order.

**Seated at their own workstations, typing (user, 2026-12-28).** `RandomCoworker` extends `OfficeCoworker`, which extends `PaperDollWalker`, and that class owns `seated` and `using_computer`. Seated turns the legs 80° forward and hides the contact shadow; using the computer plays the typing arms, 78° forward with a tap, in a 1.5 s burst at the start of each idle loop. `OfficeCoworker` forces `stroll_distance` to 0 when seated. The setup copies floor 2's Ana exactly:

- `ReceptionChair` (`office_chair`) at group-local (0, 0, -0.5667), turned 0°;
- `ReceptionLaptop` (`laptop`) on the counter's back strip, turned 0°;
- Ana at the chair's world position + (0, **0.12**, **+0.05**), scale 1.34, `seated` and `using_computer` true.

**Where each workstation goes.** Each workstation goes on the staff side of its own station desk, not on a separate `office_desk`. Three more desks would crowd the room, and the station desk already is the clerk's counter, as Ana's is. On every station desk the only free top space is local x -0.17 to 0.41, between the holder (and its plate) and the supply, so each laptop sits at local x 0.12 and each chair and clerk line up behind it. The laptop is the existing `laptop.tscn`: an open cream laptop, screen and keys on -Z, no `Label3D`, no digits, no collision. Its back faces the camera, so it cannot read as a number's home. `guest_monitor` and `registration_monitor` are ruled out, because both carry a digit `Text` and a title and are floor 2 and floor 1's counted displays. `office_desk` is not needed.

| Station | Laptop (world centre; footprint) | Chair (world origin; footprint; turn) | Clerk (world; pose) | Clearances |
| --- | --- | --- | --- | --- |
| Sign-in (`LogDesk`, z -0.85) | (0.18, 0.903, -1.00); x -0.10 to 0.46, z -1.217 to -0.783; lid top 1.26 | (0.18, 0, -1.70); x -0.25 to 0.61, z -2.125 to -1.342; 0° | (0.18, **0.12**, -1.65); seated, typing | 0.275 from the kiosk, 0.18 from the passes; the cable's `DeskRun` passes 0.0075 behind the laptop and the `Drop` 0.055 in front of the chair; chair on the rug (back edge -2.203) |
| Queue (`Queue`, z -1.25) | (-4.32, 0.903, -1.40); x -4.60 to -4.04, z -1.617 to -1.183 | (-4.32, 0, -2.10); x -4.75 to -3.89, z -2.525 to -1.742; 0° | (-4.32, **0.12**, -2.05); seated, typing | 0.30 from the hooks' plate; 0.67 from the lamp; chair on the rug (back edge -2.602) |
| Stock (`Stock`, z -2.70) | (5.08, 0.903, -2.85); x 4.80 to 5.36, z -3.067 to -2.633 | (5.08, 0, -3.55); x 4.65 to 5.51, z -3.975 to -3.192; 0° | (5.08, **0.12**, -3.50); seated, typing | 0.15 from the fresh pack, clear of the card plate; chair 0.125 in front of the cabinets and 0.31 from the lamp |

| Node | Gender | `look_seed` | Hand pick | Look (cast together, checked 2026-12-28) |
| --- | --- | --- | --- | --- |
| `Staff/SignInClerk` | Woman (1) | **6465** | `accessory_1` = "None" (the seed's pick is a cap, which would echo Pip's cap) | dark-brown bob, glasses, cream sweater, deep skin |
| `Staff/QueueClerk` | Man (2) | **6466** | none | short chestnut hair, denim polo, fair skin |
| `Staff/StockClerk` | Woman (1) | **6467** | none | long blonde hair, sage polo, badge, light skin |

All three: **`seated` true, `using_computer` true**, `stroll_distance` 0 (forced by `seated` anyway), `face_camera_when_idle` true (default), `walk_speed` default. The desk fronts hide the forward legs, as Ana's counter does.

- **Names:** no hair-and-colour match to Pip (orange cap and polo), Ana (dark bun, pink/lilac), Hana (dark bun, purple, glasses), the Manager (short brown hair, green shirt, gold tie) or the Director (silver hair, blue suit, red tie). The catalogue's own "resembles" rules pass. 4299-4301 were rejected (all three cast with the same deep skin), and 4266 too (a chestnut bun with a sage polo and badge is close to the Manager).
- **Aim and pickups:** `coworker_rig.tscn` and `RandomCoworker` have no physics body. `PaperDollWalker` builds a sphere query only when `collide_with_world` is true (default false). So the interaction ray and the nearest-object fallback, which only look at bound objects, can never hit a clerk. `laptop.tscn` has no collision either. The chairs do (0.57 × 0.8 × 0.52 native) but they sit behind the desks, where the player never aims. Every clerk sits behind its desk's back edge, and every pickup is used from the front.
- **Walking:** the player keeps the other walkers' personal space (0.4 × 1.34 = 0.54 m from their feet); see "Spill and walkways". A clerk's `stroll_distance` of 0 means it never moves, and with `walk_area` unset nothing else can move it.
- **Visual:** each card is about 0.88 m wide and roughly 1.25-1.35 m tall seated at 1.34. The counted props and laptops are nearer the camera than their clerk, so they draw over the clerk, never under. In the mock (`f3_fix2_mock_cam.png`) no clerk or laptop overlaps a plate, the kiosk screen, a pass stack or a bin.

### Spill and walkways (r5 fix)

- **Spill gap:** with the spill at (-1.95, 0, 0) its collision (right edge x -1.5375) is 0.34 m from the desk's end (-1.20), less than the player's 0.44 m width. Between the desk end and the spill's visible edge (-1.49) is only 0.29 m of rug, narrower than the player.
- **Detour:** the straight lines from the lift landing's near and far corners to the kiosk front (-0.72, -0.43) pass x -1.95 at z -0.29 and 0.12, both inside the spill. A player coming from behind the desk is stopped at z -0.78 by the same gap. So every way to the kiosk goes round the front of the spill and its sign.
- **Queue side:** the queue desk's end (-3.30) is 0.94 m from the spill's collision; the spill clears the queue rug by 0.57.
- **Walkways:** the RUN console (z ≥ 1.78) is 0.95 m in front of the sign (z ≤ 0.83). Behind the sign-in desk, the copier panels (-3.606) are 1.40 m from the rug and chair (-2.203) and 1.42 m from the clerk's personal space (-2.19). The copier is 2.33 m from the stock rug. The stock desk's front (z -2.28) and rug (z -1.873) are 0.93 m and 0.52 m from the right-wall planter (z -1.35). The 0.50 m gap between the sign-in desk's right end and its planter is passable but not a required route.
- **Walk to each bin:** about 6 m from the queue desk to QUEUE (east past the desk end, north through the 0.94 m gap), about 6 m from the kiosk to LOG (round the desk's right end, 1.27 m clear of the clerk), and about 4 m from the card stock to CARDS. None crosses the spill.
- **Clearances:** the closest gaps are 0.0075 m (the cable behind the sign-in laptop), 0.02 m (queue rug to the coat stand), 0.048 m (stock rug to the cabinets) and 0.05 m (the coat stand to the landing; the queue lamp behind the queue desk). Each chair is 0.07 behind its desk. Nothing overlaps except rugs under their desks, chairs and lamps, plant edges, the spill's edge under the sign-in rug, the cable under the sign-in rug and chair, the sign in the spill, and the floor-owned panels in their desks or copier.
- **Clear floor:** about 68 % (rugs counted as furnished).

### Zones (r5 fix)

| Zone | Job | Anchor | Contents |
| --- | --- | --- | --- |
| 1 Arrival and queue (left) | step off the lift, hang a coat, sit, hang a waiting badge; C3 | the sage rug under the staffed queue desk | lift landing (clear); coat stand beside the lift (moved); two waiting chairs along the front-left wall (moved); rug, `QueueDesk` with hooks and badges, `QueueClerk` seated at his own laptop and chair, floor lamp at the back-left corner; archive shelf; two corner planters |
| 2 Copy point and sign-in (centre, focal) | sign guests in and copy every count; C1, C4 and every copy step | **the photocopier** (now ×1.875) under the floor board | copier with the QUEUE, LOG and CARDS bins on a captioned ledge, copy paper; cable; cream rug, sign-in desk with kiosk and passes, `SignInClerk` seated at a laptop and chair, planter at the right end; spill and sign at the left end |
| 3 Records and card stock (back right) | the cards are kept with the records; C2 | the sage filing cabinets | cabinets, folder, papers, box; cream rug, `StockDesk` centred on the cabinets with tray and pack, `StockClerk` seated at a laptop and chair between desk and cabinets, floor lamp at the back-right corner; right-wall planter |
| 4 RUN (front centre) | run and check | the RUN console | Pip; the front-right lamp and planter close the corner |

### Top-down plan (r5 fix)

One character is 0.25 m; x runs from -7.0 (left) to 7.0; each row's z is on the right; the back wall is at the top. `:` outlines the four zones. Generated from the coordinates above.

```text
===bbbbbbbbbbb=====BBBBBBBBBBBBBBBBBBB=======mmmmmmm======   z -5.12
| :PPP:SSSSS:::::::::::::::::::::::::::: :xxxFFFFFFF:::  |   z -4.87
| :PPP SSSSS      ::     CCCCCCCC      : :xxxFFFFFFF  :  |   z -4.62
| :PPP            ::     qqCllCrr      : :xxxFFFFFFF  :  |   z -4.37
| :               ::     qqlllrrr      : :   FFFFFFF  :  |   z -4.12
w :               ::     nnnnnnnn      : :-----HHHH-LLL  |   z -3.87
whh               ::     nnnnnnnn      : :-----HWWH-LLLhhw   z -3.62
whh               ::         c         : :-----HWWH--L-hhw   z -3.37
whh               ::         c         : :--TTTTTaTTT--hhw   z -3.12
whh               ::         c         : :--tttTaaaTTT-hhw   z -2.87
whh  ~~~~~~~~~~~~ ::         c         : :--ttttaaTfTT-  |   z -2.62
whh  ~~~~~HHHH~~~ ::         c         : :--tttTTTTfTT-  |   z -2.37
whh  LLL~~HWWH~~~ ::   -----HHH----    : :-------------  |   z -2.12
whh  LLL~~HHHH~~~ ::   -----HHHH---    : : ------------  |   z -1.87
whh  ~QQQQQaaQQQ~ ::   -----HWWH---    : ::::::::::::::  |   z -1.62
| :  ~ooooaaaQQQ~ ::   -----HHHH---    :             PPhhw   z -1.37
| :  ~ooooQQQggQ~ ::   -kkkkaaaDDD-PPP :            PPPhhw   z -1.12
| :  ~QQQQQQQQQQ~ :%%%%-kkkkaaaDDD-PPP :            PPPhhw   z -0.87
| :  ~~~~~~~~~~~~ :%%%%-DkkkDDDDDD-PPP :             PPhhw   z -0.62
| KKK~~~~~~~~~~~~ :%%%%--DDDDDDDD--    :               hhw   z -0.37
| KKK             :%%%%------------    :               hhw   z -0.12
E >>>>>           :%%%%                :               hhw   z  0.13
E>>>>>>           :%!!%                :               hhw   z  0.38
E>>>>>>           :%!!%                :            LLLhhw   z  0.63
E>>>>>>           :: !                 :            LLLhhw   z  0.88
E>>>>>>           ::::::::::::::::::::::               h w   z  1.13
E>>>>>>           :     ::::::::::::                     |   z  1.38
E>>>>>>           :     :          :                     |   z  1.63
| :vvv            :     :  RRRR    :                     |   z  1.88
| :vvv            :     :  RRRR    :                     |   z  2.13
| :vvv            :     :   RR     :                   hhw   z  2.38
whhvvv            :     :      ii  :                   hhw   z  2.63
whhvvv            :     :          :                   hhw   z  2.88
whhvvv            :     ::::::::::::                   hhw   z  3.13
whhvvv            :                                    h w   z  3.38
| :PPP:::::::::::::                                 PPP  |   z  3.63
|  PPP                                              PPP  |   z  3.88
|  PPP                                              PPP  |   z  4.13
|                                                        |   z  4.38
```

| Mark | Meaning |
| --- | --- |
| `=` `\|` `w` `h` | walls, windows, heater cabinets |
| `B` `b` `m` | floor board; banner and clock; lobby emblem |
| `E` `>` | lift; landing kept clear |
| `~` `-` | sage rug (queue); cream rugs (sign-in, stock) |
| `W` `H` `a` | a clerk (`random_coworker`, seated, typing) in an `office_chair`; the clerk's `laptop` on the station desk |
| `L` `P` `S` `K` `v` | floor lamp; `floor_planter`; archive shelf; coat stand; waiting chairs (turned 90°, facing +X) |
| `Q` `o` `g` | zone 1: queue desk; waiting hooks (`GuestTray`); badge supply (`GuestToken`) |
| `C` `q` `l` `r` `n` | zone 2: copier; its QUEUE, LOG and CARDS bins; the new caption ledge |
| `c` | zone 2: the floor cable (hidden under the ledge, and under the sign-in rug and chair at its other end) |
| `D` `k` `p` | zone 2: sign-in desk; kiosk (`VisitorTray`); guest passes (`VisitorToken`) |
| `%` `!` | spill; wet-floor sign |
| `F` `x` `T` `t` `f` | zone 3: filing cabinets; archive box; stock desk; card tray (`CardTray`); fresh pack (`CardToken`) |
| `R` `i` | RUN console; Pip |

### Decor and planter moves (r5 fix)

| Piece | From | To | Why |
| --- | --- | --- | --- |
| `Queue/ChairLeft`, `ChairRight` | behind the queue desk, (-4.95 / -4.05, 0, -2.45), facing +Z | `Waiting` group, (-6.15, 0, 2.25) and (-6.15, 0, 3.05), facing +X | the clerk's workstation now takes the space behind the desk; the chairs become a waiting row by the lift |
| `Arrival/CoatStand` | (-6.2, 0, 2.65) | (-6.35, 0, -0.25) | gives the wall to the chairs; still beside the lift |
| `Queue/FloorLamp` | (-5.85, 0, -2.75) | (-5.70, 0, -2.0) | stays on the smaller rug, at the desk's back-left corner |
| `Queue/Rug` | 3.67 × 2.72, z to -3.14 | 3.06 × 2.18 (same size as the other station rugs) | covers the desk and the clerk's chair; one rug size for all three stations |
| `Spill` | (-1.75, 0, -0.4) | (-1.95, 0, 0.0) | follows the desk forward and clears the new rug while keeping the gap closed |
| `Planters/SignInRight` | - (new) | (1.95, 0, -0.85) | R4: a plant at the sign-in desk's end |
| `Stock/FloorLamp` | - (new) | (6.10, 0, -3.70) | R4: a lamp at the stock group's end, mirroring the queue lamp |
| `LogDesk/Rug`, `Stock/Rug` | - (new) | as S5 and S14 | R4: rugs under the other two stations |
| `ClerkChair` ×3, `ClerkLaptop` ×3 | - (new) | S18 | the user's request: each clerk's own workstation |
| `Stock` (the desk itself) | (4.6, 0, -3.25) | (4.9, 0, -2.70) | centred on the cabinets, with room behind for the chair |
| unchanged | archive shelf, the four corner planters, the right-wall planter, the records, the front-right lamp, Pip, RUN | | already well spaced |

### Style check (r5 fix)

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones, each with one job and anchor; the arrival nook (lift, coat stand, waiting row) is now visibly separate from the queue desk | 4 |
| R2 Focal point | copier 1.25× larger, on the centre line under the board, with the biggest digits; the sign-in desk is muted, lower and 0.40 m forward; the clerks are seated and their laptops show only small cream lid backs, no screens or digits; nothing overlaps the copier on screen | 4 |
| R3 Alignment | all 0° or 90° (chairs), on the 0.05 m grid; three identical stations (same desk, top, rug size and workstation: laptop at local x 0.12, chair 0.5667 behind); stock desk centred on the cabinets; copier, cable and sign-in desk on x 0 | 4 |
| R4 Groupings | every station is rug + desk + holder + supply + a clerk at their own chair and laptop + a lamp or plant at one end ("a desk comes with its chair and one or two desk items"); the stock group shares its rug with the cabinets; the waiting chairs sit with the coat stand and planter | 5 |
| R5 Clearance | all walkways ≥ 0.9 m (1.40 m behind the sign-in workstation, 0.93 m in front of the stock desk); the landing is clear; the spill gap stays closed (0.34 m); every chair is 0.07 behind its desk and clear of walls, cabinets and lamps | 4 |
| R6 Balance | tall pieces left (archive, planters, queue lamp, coat stand), centre (copier, planter), right (cabinets, lamp, right planter, front lamp, planter); the three seated clerks are mid-height and sit one per station, left, centre and right | 4 |
| R7 Restraint | each station desk has exactly three items (holder, supply, laptop); decor per zone stays at 2-4; about 68 % of the floor is clear; the only added seats are the three requested clerk chairs (the waiting chairs move, none are added); nothing looks like a pass, card or badge | 4 |
| R8 Palette | sage accent still three times (queue rug, bins, cabinets; the stock clerk's sage polo stands in front of the cabinets, the same spot); the orange desk tops become dark sage-grey; the new rugs are cream with ink-brown borders, the floor's base colours | 4 |
| R9 Storytelling | arrive, hang a coat, sit, hang a badge with the queue clerk, sign in at a staffed kiosk wired to the copier, cards kept by the records clerk; three clerks typing at their own workstations make it a working office | 5 |
| R10 Readability | captions and title about 12 px em; every compared digit 18-22 px cap, facing the camera; board, banner, clock and emblem clear | 4 |

Expected average: about **4.2**.

### Props test (r5 fix)

Update `test_floor_03_props.gd` (gameplay-engineer):

- **Positions and scales:**
  - `CopyPoint` at (0, 0, -4.30) × 1.875; the bin panels at sheet-local z 0.25;
  - `LogDesk` at z -0.85, `Stock` at (4.9, 0, -2.70), `Spill` at (-1.95, 0, 0);
  - both count plates at scale 1.0;
  - `ChairLeft` and `ChairRight` under `Waiting`, turned 90°;
  - the coat stand at (-6.35, 0, -0.25).
- **Staff:** exactly three `random_coworker` instances under `Staff`, in the order SignIn, Queue, Stock, with seeds 6465-6467, `seated` and `using_computer` true, scale 1.34, each at its chair + (0, 0.12, 0.05).
- **Workstations:** one `office_chair` and one `laptop` per station group at local (0.12, 0, -0.5667) and (0.12, 0.602, -0.10); the laptops have no `Label3D`.
- **Rugs:** three station rugs at scale (0.75, 1, 0.8).
- **Geometry:**
  - the copier's top-back edge in front of the board ledge (z > -4.87) and its base back off the wall;
  - the lift-to-kiosk lines cross the spill or sign;
  - spill collision to desk end < 0.44.
- **Unchanged checks:** the 9 `interactive_objects` paths and every r5 count check.

### Decisions and open questions (r5 fix)

| Topic | Recommendation |
| --- | --- |
| Caption fix | **Model change (M1 + M2)**, not a move to the upper front face. The face above the bins is upright and only 0.05-0.10 native tall behind the sheets, and upright text at this camera loses about half its height (5.2 px em now). Only a face tilted toward the camera, condensed, can reach about 12 px inside a 0.36 bin |
| If the critic still finds the captions small | widen the copier to 1.20 native (bins 0.38, plates 0.37): about 13 px em. The bins' panels grow to 0.71 m |
| Desk colour | all three desks get the `paint_sage_dark` top so the stations still match. Alternative: only the sign-in desk (it is the only one that competes with the copier), at the cost of one odd desk |
| Copier scale | 1.875, as the critic suggested. 2.0 also fits (top 1.74; origin -4.30 keeps 0.06 off the ledge) if R2 is still borderline |
| Coworker looks | seeds 6465-6467 with the sign-in clerk's cap removed. If the set-dresser's preview shows any of them reading as a named character, re-roll that one in the editor and record the new seed here |
| `look_seed` order | the looks hold only while these three are the floor's only `RandomCoworker`s, in this tree order. Adding one changes them |
| Waiting chairs | kept (moved by the lift) rather than removed; floor 3 does not count chairs, and they carry "guests sit and wait" |
| Workstations | on the staff side of each station desk (Ana's floor 2 pattern), with the existing `laptop`. A separate `office_desk` per clerk was rejected: three more desks crowd the room and split each group. No missing model. If the user wants desktop monitors instead, they need a new decor model (a slim monitor of about 0.45 × 0.35 native on a foot, with a flat keyboard, screen on -Z, no `Label3D`, cream and ink, about the laptop's footprint). Its back would face the camera and would be about twice the laptop's height, so recheck R2 |
| Stock desk distance to the cabinets | 0.98 m, filled by the clerk's chair (the critic asked for about 0.4 m closer before there was a clerk). The shared rug, the centring and the clerk tie desk and cabinets into one group |
| Asset guide row | updated to the r5 text now; add the clerks, rugs and lamp to the floor 3 row once this round is built |

### Build notes (r5 fix)

Built 2026-12-28 as specified: S1-S18, M2 and the M3 scene part (M1 and the kiosk model were reworked before the build). Differences and findings:

- **Kiosk fit:** the reworked model's back is at native z -0.322, so its local back on the desk is -0.272 (the spec said -0.268), still inside the desk's -0.28.
- **Captions:** M2 as written; each `Caption` lands on its copier caption plate (within 0.01 m of `copier_sorter_caption_N_anchor`, checked by the props test and in a close-up), so the captions stay on the sheets.
- **Measured at the overview camera (1600 × 900):** QUEUE, LOG, CARDS and SIGN IN em 12.0 px (cap 8.4); sheet digits cap 22.2; kiosk digit cap 18.7; hooks plate cap 18.0, card plate cap 17.8. "QUEUE" is 0.315 native wide (plate 0.33), "SIGN IN" 0.411 (band 0.42).
- **Clerks:** seeds 6465-6467 cast as listed (bob, glasses, cream sweater, deep skin; short chestnut hair, denim polo, fair skin; long blond hair, sage polo, badge, light skin); none read as Pip, Ana, Hana, the Manager or the Director, so no seed was re-rolled. Under the afternoon light the queue clerk's chestnut hair reads warm orange from above. Seated, each sits on the chair seat; the forward legs reach the desk's back panel, hidden by the desk at the gameplay camera, as Ana's are on floor 2.
- **Overrides** on the desk body and the chair seat are saved without `unique_id`s (as on floors 6, 9 and 10); the editor adds them on its next save.

## Revision 5 (built 2026-12-27): "The Copy Point"

**Approved 2026-12-27** with the designer's recommendations: the sign-in is a pass-tap kiosk (take a guest pass, tap it on the kiosk); the bins read QUEUE, LOG, CARDS from left to right; Pip's rule reads "A photocopy, not a live feed. The copy keeps the number the count had when you pressed Copy."; the story is retitled "The Copy Point"; the count plates are enlarged on floor 3 only (scale 0.875); the coat stand's terracotta coat is overridden with `cloth_cream_linen`. The snapshot cameras are off the floor; `snapshot_camera.glb`/`.tscn` stay in the repo, unused, until the user decides.

**Build notes (set-dresser, 2026-12-27).** Built as the layout table below, with no code changes. The scene was last saved at 22:16 and still matched r4, so no editor change was lost and no listed node was missing. Differences:

- The copier's collision box (1.10 × 0.86 × 0.46) keeps its back 0.055 m off the wainscot, as specified, but the mesh's outline reaches 0.05 m further back: the drawn back is at z -5.04, about 0.01 m off the wall. It does not clip in the renders.
- `copy_sheet` `Text` sits exactly on `copy_sheet_text_anchor` (already about 7 mm above the sheet centre, along its normal), not a further 3 mm; `sign_in_kiosk` `CountPlate/Text` and `Title` sit 5 mm in front of their anchors.
- The shared `copy_sheet.tscn` `Caption` reads the placeholder "COPY"; the floor sets QUEUE, LOG and CARDS through Editable Children.
- New groups are placed in the `Props` order `CopyPoint`, `Cable`, `LogDesk`, `Spill`, `Queue`, `Stock`, `Archive`, `Arrival`, `RightWall`, `Records`, `FrontRight`, `Planters`; `Pip` stays at the floor root as in r4.
- Measured digit heights at the overview camera (1600 × 900, cap height taken as 0.7 em): sheets about 17 px, kiosk screen about 16 px, count plates about 16 px.

**Timestamps checked (2026-12-27):** the scene was saved at 22:16 and this spec at 22:26. The scene's `Props` match the r4 tables exactly (same groups, positions and 9 interactive paths), so nobody has moved anything in the editor since the r4 build.

### Story (r5)

**Upstairs from reception, ByteWorks' quiet sage nook keeps the visitor log: guests step off the lift, hang their coat, wait on the hooks and sign in by tapping a guest pass on the kiosk. The kiosk is wired along the floor to the office photocopier under the floor board, and when the log needs a record, one press on a sorter bin prints that count onto a sheet that keeps it.**

Accent: **sage green** (`paint_sage_accent` #789278), three times, left, centre and right: the waiting rug, **the copier's three sorter bins** (new; the player learns that sage means the copy), and the filing cabinets. The snapshot cameras' sage bands go with the cameras. Yellow stays on the wet-floor sign only.

Every count has exactly one home that shows it:

| Variable (guide) | Home | Shown by |
| --- | --- | --- |
| `signed` (C1), `visitors` (C4) | `LogDesk/VisitorTray`, the **sign-in kiosk**; one tapped guest pass per guest drops into its pass slot | its screen (`CountPlate/Text`, key `visitors`) |
| `copy` (C1), `intake` (C4) | `CopyPoint/VisitorCounter`, the copier's **LOG** bin | the number on its sheet |
| `stock` (C2) | `Stock/CardTray` (unchanged) | its `CountPlate` (`cards`) |
| `saved` (C2) | `CopyPoint/CardCounter`, the **CARDS** bin | its sheet |
| `queue` (C3) | `Queue/GuestTray` (unchanged) | its `CountPlate` (`guests`) |
| `snapshot` (C3) | `CopyPoint/GuestCounter`, the **QUEUE** bin | its sheet |

Nothing else in the room shows a digit: the copier's control panel has the word COPY and no number, the passes and captions carry no digits, and the sheets start at "0".

### How the room tells the story (r5)

| Lore beat | In the room |
| --- | --- |
| A quiet nook upstairs from reception that keeps the visitor log | the sign-in desk stays on the centre line; the visitor log is now digital: the kiosk on it counts guests as they sign in |
| The copy is a photocopy, taken once, and stays put | one photocopier on the centre line under "COPYING VALUES"; three face-up sorter bins, each labelled with what it copies; pressing a bin prints that count on its sheet |
| The kiosk feeds the copier | a dark cable runs from the kiosk across the desk top, down its back and straight along the room's centre line into the copier's base under the LOG bin |
| Bins match the room | left to right the bins read QUEUE, LOG, CARDS, the same order as the queue desk (left), the sign-in desk (centre) and the card stock (right) |
| Guests arrive and wait | a coat stand by the lift; the waiting hooks and two waiting chairs on the sage rug |
| Old logs are kept | an archive shelf of past log folders in the back-left corner, balancing the filing cabinets on the right |
| The coffee spill on the way in | `Spill` and `WetFloorSign` unchanged; every straight line from the lift landing to the kiosk crosses the spill or the sign |
| Pip has come up to help | Pip by RUN, unchanged |

### Guest sign-in: book or kiosk (r5)

| | (a) Sign-in book on a lectern | (b) Digital sign-in kiosk (recommended) |
| --- | --- | --- |
| What it is | a book on a lectern with 9 ruled-line drop spots and a count plate, and an endless supply beside it | a tablet on a desk stand whose screen shows the count, with a slot for tapped guest passes; an endless stack of guest passes beside it; a cable to the copier |
| Lore fit | strong for "visitor log" and for Pip's "the number the page had". Weak link to the copier: the player has to imagine the page being photocopied | strong: the cable shows that the copier reads the kiosk. A self-service kiosk also explains why the clerk's chair can go |
| Readability (R10) | signatures are tiny lines; the number still needs a count plate on the lectern | the screen is a natural home for a number; its digit is the same size as the two count plates (about 14 px at the overview) |
| R4 and R7 | a lectern is a fourth kind of furniture, and the third station would no longer match the other two | kiosk plus pass stack on a `registration_desk`, exactly like the other two stations (holder left, supply right) |
| Code | none **only** if the supply is a sticker or slip. A pen holder does not work as asked: `_add_copy_to_tray` duplicates the supply's own `Model` onto every line, so each signature would be a lying pen. Fixing that needs new code (a separate "placed" mesh) | **none** if each sign-in is "take a guest pass, tap it on the kiosk" (tray plus endless token, the same code as the hooks and the card tray). A bare "tap the screen = +1" kiosk needs new code and a new undo control (see below) |
| Over-tap undo | use the book empty-handed: it gives back the last entry | use the kiosk empty-handed: it hands back the last pass (`visitors` − 1); put it back on the stack. Same as taking a badge off the hooks |

**Recommendation: (b), as a pass-tap kiosk.** It is what the user leans toward, needs no code, keeps the three stations identical, and has the same undo as C3. The difference from the user's wording: a sign-in is two actions (pick up a guest pass, tap it on the kiosk), not one bare tap. That is also how the other two stations work.

**Answers to the wiring questions (verified in code):**

- **Floor 2's `GuestCounter` does not step +1 any more.** `guest_monitor.tscn` is a named `COUNTER_DISPLAY` whose mirror key `guests` does not exist on floor 2, so `_use_counter_display` emits `value_entry_requested` and the player types the value into `CounterValuePrompt`. Its concept key is its own id (`guest_counter`), not `guests`.
- **A kiosk called `VisitorKiosk` does not register `visitors` today.** `_classify_prop` has no "kiosk" rule, so it gets `PropRole.NONE` and only logs "used". If it were called `…Counter`, it would become a typed counter keyed by its own id, and the LOG bin (`visitor_counter`, which looks up key `visitors` when it is used) would find nothing and turn into a typed counter too. Two `COUNTER_DISPLAY`s cannot share a key: only a tray, or a new kiosk role, can **own** `visitors`.
- **With the recommended wiring there is no double mirror.** The kiosk is named `VisitorTray` (role TRAY, kind `visitor`, key `visitors`). Only the LOG bin is a `COUNTER_DISPLAY`, and it copies `visitors` once each time it is used.
- **Nested `interactive_objects` paths work.** `WorldFloorInteractableBinder._bind_configured_object_paths` calls `floor_root.get_node_or_null(path)` (any depth, inside instanced scenes too) and builds the object id from the node's own name (`to_snake_case`), adding `_2` if a name repeats. Aiming walks up from the hit collider to the nearest bound node (`_find_bound_slot_for_node`), so each bin's own front panel picks that bin, and the copier's body picks nothing. Even so, the spec puts the three bins as **siblings** of the copier under `CopyPoint`, so the paths stay short (`Props/CopyPoint/VisitorCounter`).
- **Bin spacing.** Each bin gets its own front panel, 0.51 m wide (0.34 native × 1.5), side by side across the copier's 1.65 m front. The r4 station panels were 0.66-0.69 m. The forward ray accepts a hit up to 0.85 m away, and the nearest-object fallback compares sheets 0.54 m apart. That should be enough to aim at; if playtesting finds it fiddly, widen the copier to 1.20 native (bins 0.38, panels 0.57 m).
- **No in-game reset.** `reset_room_objects` has no caller outside the tests, so C4 starts from C1's state (kiosk at 6, LOG sheet at 4). One more pass makes 7.

**If the user wants a bare "tap = +1" kiosk anyway** (not recommended), this is the code needed in `room_concept_actions.gd`, about 30 lines plus a test:

1. `enum PropRole`: add `KIOSK`.
2. `_classify_prop`: `elif id_lower.contains("kiosk"): role = PropRole.KIOSK` before the `counter` rule.
3. `_register_role_concept`, `KIOSK`: register a `CONCEPT_KIND.COUNTER` with the key `_pluralize_kind(_extract_kind_prefix(object_id, "kiosk"))` (`visitors`), `{"min": 0}`, and `_apply_value_display(object_id, "0")`.
4. `use_object`, `KIOSK`: a new `_use_kiosk` that performs `ACTION.INCREMENT`, writes the new value with `_apply_value_display`, and records "Guest signed in └── visitors = n".
5. `reset_room_objects`: set kiosk labels back to "0".
6. **Undo:** there is no existing control for it. It would need a new mechanic (a second "Sign out" key on the kiosk, or a typed fallback through `value_entry_requested`), and neither guide has one. This is why (b) uses the pass-tap version.

### Focal point (r5, R2)

**The copier is the focal point.** It is the one piece used in all four challenges, and it sits directly under the "COPYING VALUES" board on the room's centre line, framed by the two inner back pilasters and their sconces and, lower down, by the archive shelf (left) and the filing cabinets (right). The sign-in desk stays on the same axis in front of it, as a low (0.91 m) counter, so the two read as one column: board, copier, cable, kiosk. **The clerk's chair goes**, because the kiosk is self-service: it was the only tall piece between the copier and the camera. The cable runs straight up the centre line from the desk to the copier and leads the eye there.

Walks from each station front to its bin: card stock to CARDS about 3.6 m; sign-in desk to LOG about 6.1 m (round the desk's right end, because the spill closes the left); queue desk to QUEUE about 5.9 m (east past the desk end, then up the clear strip between the waiting zone and the spill). All three are similar and none crosses the spill.

### Challenge walkthrough (r5)

All stations start empty: kiosk screen and plates "0", sheets "0", supplies full. RUN is `RoomShellArched/RunConsole` at (0, 0, 2.1).

| Challenge | Step | Object | Code path | Starting state |
| --- | --- | --- | --- | --- |
| obstacle | from the lift, walk round the front of the spill and the sign | `Spill/FloorSpill`, `Spill/WetFloorSign` | none (collision) | always there |
| C1 `signed = 4` | take a guest pass, tap it on the kiosk; four times | `LogDesk/VisitorToken` (endless), `LogDesk/VisitorTray` | existing `_use_token`, `_use_tray`, `_add_copy_to_tray`, `_apply_value_display` | screen "0", slot empty |
| C1 `copy = signed` | walk to the copier, press the LOG bin | `CopyPoint/VisitorCounter` | existing mirror branch of `_use_counter_display`: copies `visitors` (4) into its `Text`; logs "Log Copy checked └── visitors = 4" | sheet "0" |
| C1 `signed = 6` | two more passes | token, kiosk | existing | screen 6, LOG sheet stays 4 |
| C2 `stock = 3`, `saved = stock`, `stock = 5` | three cards into the tray; press the CARDS bin; two more cards | `Stock/CardToken`, `Stock/CardTray`, `CopyPoint/CardCounter` | existing (`cards`) | plate 5, CARDS sheet 3 |
| C3 `queue = 2`, `snapshot = queue`, `queue = 1` | hang two badges; press the QUEUE bin; use the hooks empty-handed to take one badge off, and put it back on the supply | `Queue/GuestToken`, `Queue/GuestTray`, `CopyPoint/GuestCounter` | existing (`guests`, `_use_tray` take-back, `is_object_aimable` return) | plate 1, QUEUE sheet 2 |
| C4 `visitors = 7`, `intake = visitors`, `visitors = 9` | the kiosk again: one more pass (from C1's 6), press LOG, two more passes | visitor station, LOG bin | existing | kiosk 9, LOG sheet 7 |
| over-tap | use the kiosk empty-handed: it hands back the last pass; put it on the stack | `VisitorTray`, `VisitorToken` | existing `_use_tray` take-back | - |
| RUN | after each step | `RoomShellArched/RunConsole` | existing | - |

Nine passes fill the kiosk slot's 3 spots × 3 layers (`MAX_STACK_LAYERS` 3), so C4's 9 is fully visible.

### Code changes (r5)

**None required.** The r4 reset loop (`for counter_id in _counter_mirror_keys: _set_counter_label_text(..., "0")`) is already in `reset_room_objects` and covers the three bins. Classification already makes `VisitorTray`/`CardTray`/`GuestTray` trays, the three `*Token`s tokens and the three `*Counter`s mirror displays (`set_counter_value` refuses mirrors, so the typed prompt never opens on a bin).

- Optional, unchanged from r4: one line in the mirror branch of `_use_counter_display` storing the copy in the bin's own concept (`perform_player_action(counter_id, ACTION.SET_VALUE, value)`), so a RUN check could read it later.
- **Tests (gameplay-engineer):** rewrite `features/world/tests/unit/objects/test_floor_03_props.gd` for r5 (see "Props test (r5)"). The r4 unit test in `test_room_concept_actions.gd` (tray, endless token, mirror counter, reset) already covers the logic; only its fixture names need to match if it builds a `visitor_sheet`.

### Zones (r5)

| Zone | Job | Anchor | Contents |
| --- | --- | --- | --- |
| 1 Arrival and queue (left) | step off the lift, hang a coat, wait to be logged; C3 | the sage rug under the queue desk | lift landing (clear); **coat stand** by the lift (new); rug; `QueueDesk` with waiting hooks and badge supply; two waiting chairs; floor lamp; **archive shelf** of past logs in the back-left corner (new); two corner planters |
| 2 Copy point and sign-in (centre, focal) | sign guests in and copy every count; C1, C4 and every copy step | **the photocopier** under the floor board | copier with QUEUE, LOG and CARDS bins and copy paper on its lid; the cable; the sign-in desk with kiosk and guest passes; the spill and wet-floor sign beside the desk |
| 3 Records and card stock (back right) | where the cards are kept; C2 | the sage filing cabinets | cabinets, folder, papers, archive box (r3); `StockDesk` with card tray and fresh pack; **planter** on the right wall (new) |
| 4 RUN (front centre) | run and check | the RUN console | Pip; the front-right lamp and planter close the corner |

### Top-down plan (r5)

One character is 0.25 m; x runs from -7.15 (left) to 7.15, each row's z is on the right; back wall at the top. `:` outlines the four zones (snapped to the 0.25 m grid). Generated from the layout coordinates below.

```text
===bbbbbbbbbbb=====BBBBBBBBBBBBBBBBBBB=======mmmmmmm======   z -5.12
| PPPPSSSSSS:::::::::::::CCCCCCC::::     :xxxFFFFFFF:::  |   z -4.87
| PPPPSSSSSS      ::     qqllrrr   :     :xxxFFFFFFF  :  |   z -4.62
| PPPPSSSSSS      ::     qqllrrr   :     :xxxFFFFFFF  :  |   z -4.37
| PPPP            ::        c      :     :   FFFFFFF  :  |   z -4.12
w :               ::        c      :     :            :  |   z -3.87
wh:               ::        c      :     :TTTTTTTTTT  : hw   z -3.62
wh:               ::        c      :     :ttttTTTTTT  : hw   z -3.37
wh:~LLL~~~~~~~~~~~::        c      :     :ttttTTTffT  : hw   z -3.12
wh:~LLLvvvvvvv~~~~::        c      :     :ttttTTTffT  : hw   z -2.87
wh:~LLLvvvvvvv~~~~::        c      :     :            :  |   z -2.62
wh:~LLLvvvvvvv~~~~::        c      :     ::::::::::::::  |   z -2.37
wh:~~~~vvvvvvv~~~~::        c      :                     |   z -2.12
wh:~~~~~~~~~~~~~~~::        c      :                     |   z -1.87
wh:~~QQQQQQQQQQQ~~::   DDDDDcDDDDD :                     |   z -1.62
| :~~hhhhhQQQQQQ~~::   DkkkDDDDDDD :                PPP hw   z -1.37
| :~~hhhhhQQQgQQ~~:%%%%DkkkDDDDpDD :                PPP hw   z -1.12
| :~~hhhhhQQQgQQ~~:%%%%DDDDDDDDDDD :                PPP hw   z -0.87
| :~~~~~~~~~~~~~~~:%%%%%           :                PPP hw   z -0.62
| :~~~~~~~~~~~~~~~:%%%%%           :                    hw   z -0.37
| :               :%%%%%           :                    hw   z -0.12
E >>>>>           :%!!!%           :                    hw   z  0.13
E >>>>>           :%!!!%           :               LLLL hw   z  0.38
E >>>>>           ::::::::::::::::::               LLLL hw   z  0.63
E >>>>>           :                                LLLL hw   z  0.88
E >>>>>           :                                LLLL hw   z  1.13
E >>>>>           :                                      |   z  1.38
E >>>>>           :     ::::::::::::                     |   z  1.63
| :               :     :  RRR     :                     |   z  1.88
| :               :     :  RRR     :                     |   z  2.13
| KKK             :     :  RRRiii  :                    hw   z  2.38
whKKK             :     :     iii  :                    hw   z  2.63
whKKK             :     ::::::::::::                    hw   z  2.88
wh:::::::::::::::::                                     hw   z  3.13
wh                                                      hw   z  3.38
| PPPP                                              PPP  |   z  3.63
| PPPP                                              PPP  |   z  3.88
| PPPP                                              PPP  |   z  4.13
|                                                        |   z  4.38
```

| Mark | Meaning |
| --- | --- |
| `=` `\|` `w` `h` | walls, windows, heater cabinets |
| `B` `b` `m` | floor board; banner and clock; lobby emblem |
| `E` `>` | lift; landing kept clear |
| `~` `L` `v` `K` `S` | zone 1: sage rug, floor lamp, two waiting chairs, coat stand (new), archive shelf (new) |
| `Q` `h` `g` | zone 1: queue desk; waiting hooks (`GuestTray`); badge supply (`GuestToken`) |
| `C` `q` `l` `r` | zone 2: copier; its QUEUE (`GuestCounter`), LOG (`VisitorCounter`) and CARDS (`CardCounter`) bins |
| `c` | zone 2: kiosk-to-copier floor cable on the centre line |
| `D` `k` `p` | zone 2: sign-in desk; kiosk (`VisitorTray`); guest passes (`VisitorToken`) |
| `%` `!` | spill; wet-floor sign |
| `F` `x` `T` `t` `f` | zone 3: filing cabinets; archive box; card stock desk; card tray (`CardTray`); fresh pack (`CardToken`) |
| `R` `i` | RUN console; Pip |
| `P` | `floor_planter` (two r3, front right r4, right wall new) |

### Layout (r5)

Groups marked "× 1.5" are scaled 1.5 (children local; multiply by 1.5 for world offsets). Every turn is 0°; everything faces +Z. Each puzzle piece keeps a floor-owned `Body/FrontCollision` panel, as in r4.

**Remove:** `LogDesk/Desk` (`office_desk`), `LogDesk/ClerkChair` (and its seat material override and both `[editable path]` lines), `LogDesk/VisitorTray` (`visitor_sheet`), `LogDesk/VisitorToken` (`visitor_token` stickers), `LogDesk/PaperStack`, the three snapshot cameras `LogDesk/VisitorCounter`, `Stock/CardCounter`, `Queue/GuestCounter` with their `Body` panels, the `BoxShape3D_front_log` sub-resource, and the now-unused `ext_resource`s (`office_desk`, `office_chair`, `visitor_sheet`, `visitor_token`, `snapshot_camera`).

| Group (world origin) | Piece | Scene | Asset ID | Purpose | Local position | World centre; footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `CopyPoint` (0, 0, -4.65) × 1.5, new | `Copier` | `copier_sorter.tscn` (missing) | UI-02 / copier variant | focal point; the copy machine | (0, 0, 0) | x -0.825 to 0.825, z -4.995 to -4.305, top y 1.29 (0.15 under the board ledge) | 0° | +Z | yes (its own body) |
| | `GuestCounter`, label "Queue Copy", `Caption` "QUEUE" | `copy_sheet.tscn` (missing) | UI-02 variant | `snapshot` home | (-0.36, 0.62, 0.11), the `bin_1` anchor | (-0.54, 0.93, -4.485) | 0° | sheet up and +Z (30° tilt) | panel only |
| | `VisitorCounter`, label "Log Copy", `Caption` "LOG" | `copy_sheet.tscn` | UI-02 variant | `copy`/`intake` home | (0, 0.62, 0.11) | (0, 0.93, -4.485) | 0° | as above | panel only |
| | `CardCounter`, label "Cards Copy", `Caption` "CARDS" | `copy_sheet.tscn` | UI-02 variant | `saved` home | (0.36, 0.62, 0.11) | (0.54, 0.93, -4.485) | 0° | as above | panel only |
| | each bin's `Body/FrontCollision` | new `BoxShape3D_front_bin` 0.34 × 0.5 × 0.02 | - | aim target | bin-local (0, -0.25, 0.13) | 0.51 m wide panels, world y 0.18 to 0.93, z -4.295, side by side | 0° | - | yes |
| | `CopyPaper` | `paper_stack.tscn` | decor | copy paper on the lid | (-0.35, 0.86, -0.12) | (-0.525, 1.29, -4.83) | 0° | up | no |
| `Cable` (0, 0, 0), scale 1, new | `KioskRun`, `DeskRun`, `Drop`, `FloorRun` | floor-owned `MeshInstance3D` + `BoxMesh`, material `wood_ink_trim` #5a3a22 | decor | the kiosk-to-copier link | sizes: (0.04, 0.015, 0.22) at (-0.72, 0.918, -1.47); (0.76, 0.015, 0.04) at (-0.36, 0.918, -1.60); (0.04, 0.91, 0.015) at (0, 0.455, -1.68); (0.04, 0.015, 2.62) at (0, 0.018, -3.00) | floor run x -0.02 to 0.02, z -4.31 to -1.69, into the copier base under LOG | 0° | - | no |
| `LogDesk` (0, 0, -1.25) × 1.5, keep the name | `SignInDesk` | `registration_desk.tscn` | FUR-01 variant | the sign-in counter, same as the other two | (0, 0, 0) | x -1.20 to 1.20, z -1.67 to -0.83, top y 0.91 | 0° | +Z, sage end -X | yes |
| | `VisitorTray`, label "Sign-in Kiosk" | `sign_in_kiosk.tscn` (missing) | UI-02 variant, drop spot | `signed`/`visitors` home | (-0.48, 0.60, 0.05) | (-0.72, 0.90, -1.175); x -0.945 to -0.495, z -1.355 to -0.995; top y 1.62 | 0° | screen +Z, 30° back | panel (0, -0.32, 0.24), `BoxShape3D_front_station` |
| | `VisitorToken`, label "Guest Passes", `endless_supply = true` | `guest_pass.tscn` (missing) | PRP-01 | pass stack | (0.48, 0.60, 0.10) | (0.72, 0.90, -1.10) | 0° | up | panel (0, -0.32, 0.19) |
| `Queue` (-4.5, 0, -1.25) × 1.5, keep | as r4 (rug, `QueueDesk`, `GuestTray`, `GuestToken`, chairs, lamp) | as r4 | | | as r4 | as r4 | 0° | +Z | as r4 |
| | `GuestTray/CountPlate` override (`[editable path="Props/Queue/GuestTray"]`) | - | - | R10: digits about 14 px | scale 0.875 (was 0.5), position (0, 0.36, -0.16) (was (0, 0.27, -0.12)) | plate about 0.55 m wide, top y 1.63, back z -1.53 | 0° | +Z, 30° back | no |
| `Stock` (4.6, 0, -3.25) × 1.5, keep | as r4 (`StockDesk`, `CardTray`, `CardToken`) | as r4 | | | as r4 | as r4 | 0° | +Z | as r4 |
| | `CardTray/CountPlate` override (`[editable path="Props/Stock/CardTray"]`) | - | - | R10 | scale 0.875, position (0, 0.36, -0.16) (was (0, 0.26, -0.12)) | top y 1.63 | 0° | +Z | no |
| `Archive` (-4.9, 0, -4.70) × 1.25, new | `Shelf` | `storage_shelf.tscn` | decor | old visitor logs; balances the cabinets | (0, 0, 0) | x -5.56 to -4.24, z -4.955 to -4.445 (0.095 off the wainscot), top y 1.89 (under the banner at 2.30) | 0° | +Z | yes |
| | `Folder` | `file_folder.tscn` | decor | a past day's log | (-0.2, 0.777, 0), shelf 3 | (-5.15, 0.97, -4.70) | 0° | +Z | no |
| | `Papers` | `paper_stack.tscn` | decor | loose log sheets | (0.2, 0.447, 0), shelf 2 | (-4.65, 0.56, -4.70) | 0° | up | no |
| `Arrival` (0, 0, 0), scale 1, new | `CoatStand` | `coat_stand.tscn`, scale 1.5 | decor | guests hang their coats | (-6.2, 0, 2.65) | x -6.50 to -5.90, z 2.35 to 2.95; 0.10 off the heater; 0.65 m past the lift landing | 0° | - | yes |
| `RightWall` (0, 0, 0), scale 1, new | `Planter` | `floor_planter.tscn` | decor | breaks up the bare right wall | (6.2, 0, -1.0) | x 5.86 to 6.55, z -1.35 to -0.65 | 0° | - | yes |
| `Records`, `Spill`, `FrontRight`, `Planters`, `Pip` | as r4 | | | | | | | | |

`interactive_objects` holds exactly these 9 paths: `Props/LogDesk/VisitorTray`, `Props/LogDesk/VisitorToken`, `Props/Stock/CardTray`, `Props/Stock/CardToken`, `Props/Queue/GuestTray`, `Props/Queue/GuestToken`, `Props/CopyPoint/GuestCounter`, `Props/CopyPoint/VisitorCounter`, `Props/CopyPoint/CardCounter`.

**Clearances (from measured bounds, turns applied).** Copier back 0.055 m off the back wainscot (z -5.05); its top (1.29) is 0.15 m under the board ledge (y 1.44, z -5.07 to -4.87), and the copy paper (top 1.365) also stays under it. Copier front to sign-in desk back: 2.64 m. Queue desk end to spill: 1.10 m; spill to sign-in desk: 0.09 m (closed on purpose: the dry way is round the front). Stock desk to right heaters 0.80 m (a dead end, unchanged). Archive shelf to the back-left planter 0.30 m and to the queue lamp 1.42 m. Coat stand to the left heater 0.10 m, to the front-left planter 0.55 m, to the lift landing 0.65 m. Right planter to the right heater 0.05 m (against the wall), to the stock desk 1.48 m and to the front-right lamp 1.12 m. The enlarged count plates stay inside their desks (local z -0.185 to -0.035 of ±0.28) and sit behind and above their holders, so they hide no drop spot. **Spill check:** the line from the landing's far corner (-5.45, 1.7) to the kiosk front (-0.72, -0.83) is at z -0.04 at x -2.2, and from the near corner (-5.45, 0.1) at z -0.54: both inside the spill. **Copier sightline:** the camera ray to the LOG sheet passes 5.1 m above the sign-in desk. About 80 % of the floor stays clear (rug counted as furnished).

**R10 digit sizes (overview camera, 1600 × 900, about 54-60 px/m at the stations).** The r4 plates (`registration_counter` at scale 0.5 × 1.5) give a 0.15 m digit, about 8-9 px, which matches the critic. At 0.875 the digit is about 0.265 m, which gives 14 px. The kiosk digit and the sheet digits are set to the same size or larger (see Missing models), so the four numbers a player compares are the same size. At the follow camera (11.5 m) all of them are about twice as large. The bin captions (QUEUE, LOG, CARDS) read at the follow camera (about 10 px), not at the overview; at the overview the bins are told apart by position, which matches the stations' order.

### Style check (r5)

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones, one job and one anchor each; the copy point is a zone of its own | 5 |
| R2 Focal point | copier on the centre line under the board, framed by the pilasters and sconces and by the archive shelf and cabinets; clerk chair removed, so nothing tall stands between it and the camera; the cable leads to it | 5 |
| R3 Alignment | all 0°, 0.05 m grid; three identical desks with holder left and supply right at ±0.72 m; the copier, cable and sign-in desk all on x 0; plate tops and kiosk top both at y 1.62-1.63 | 4 |
| R4 Groupings | the three stations match (same desk, same two pieces, same plate size), fixing the r4 note; the copier has its paper and cable; the coat stand is at the arrival; the shelf holds its folder | 5 |
| R5 Clearance | landing, dry strip and 0.9 m routes kept; 2.64 m between the desk and the copier; pieces against walls 0.05-0.10 m off | 4 |
| R6 Balance | tall pieces: archive shelf, lamp and planters (left), coat stand (front left), copier (centre), cabinets, right planter, lamp and planter (right) | 4 |
| R7 Restraint | decor items: zone 1 folder and papers (2), plus coat stand and lamp; zone 2 copy paper (1, kept low because it is the focal zone); zone 3 folder, papers, box (3); the back-left corner, the front-left and the right wall now have one piece each; no extra seating (the clerk chair goes); no decor looks like a pass, a card or a badge | 4 |
| R8 Palette | sage three times (rug, copier bins, cabinets); dark cable on the olive tiles; yellow only on the sign. The coat stand's terracotta coat is off-theme: override it with `cloth_cream_linen` (see Decisions) | 4 |
| R9 Storytelling | arrive, hang a coat, wait on the hooks, sign in at a kiosk visibly wired to the copier, cards kept by the records, and one machine that copies each count | 5 |
| R10 Readability | every number a player compares is about 14 px or more at the overview; plates, screen and sheets face the camera; the board is clear above the copier | 4 |

### Missing models (r5)

| Model | Kind | Purpose | Size (native; placed at 1.5) | Materials | Silhouette | Scene and anchors |
| --- | --- | --- | --- | --- | --- | --- |
| `copier_sorter.glb` / `.tscn` | furniture, needed | the one copy machine; three output bins | 1.10 w × 0.86 h × 0.46 d (1.65 × 1.29 × 0.69) | body `paper_warm` #f4ecd8, base plinth and trim `wood_ink_trim`, scanner lid `kraft_body`, control panel `screen_dark` with the word COPY and buttons in `brass`, **bins `paint_sage_accent` #789278**, `ink_outline` edges; same family as `photocopier.glb` | an office copier with a finisher: a low lid and control panel along the back half; across the front top, three equal face-up output bins (each 0.34 wide × 0.24 deep with 0.02 dividers), their floors tilted back 30° so a sheet in them faces the 60° camera; a small round cable port low on the front at the centre. Must not look like a display or a desk | origin at the base centre; `Model`; `Body/Collision` 1.10 × 0.86 × 0.46 at (0, 0.43, 0). Anchors `copier_sorter_bin_1_anchor` (-0.36, 0.62, 0.11), `_bin_2_anchor` (0, 0.62, 0.11), `_bin_3_anchor` (0.36, 0.62, 0.11) (the bin floor centres), `copier_sorter_cable_port_anchor` (0, 0.03, 0.23), `copier_sorter_lid_anchor` (-0.35, 0.86, -0.12). No `Text` and no digits |
| `copy_sheet.glb` / `.tscn` | **interactive** (UI-02 variant), needed; replaces `snapshot_camera` | one printed copy in a bin | sheet 0.30 × 0.26 × 0.004, tilted back 30° (0.45 × 0.39 placed) | `paper_warm`, `ink_outline` edge | a single sheet lying in the bin, with a faint ruled header line; must fit inside a 0.34 × 0.24 bin footprint | origin at the bin anchor (the scene root is not rotated; only the sheet mesh and `Text` are tilted 30°); `Model`; `Text` (Fredoka bold, `screen_dark` #2a2b26, `font_size` 128, `pixel_size` 0.0024, "0", 3 mm above the sheet centre, same tilt; digit about 0.29 m placed, about 15 px); `Caption` (Fredoka bold, ink, `font_size` 64, `pixel_size` 0.0016, upright, facing +Z, at (0, -0.05, 0.125) on the copier front just under the bin lip; text set per instance: QUEUE / LOG / CARDS; "QUEUE" must fit in 0.32). No collision |
| `sign_in_kiosk.glb` / `.tscn` | **interactive** (tray role), needed | the visitor log: guests tap a pass, the screen shows the count | 0.40 w × 0.48 h × 0.24 d (0.60 × 0.72 × 0.36) | base and stem `wood_ink_trim`, base plate `wood_warm`, bezel `paper_warm`, screen `screen_dark`, pass slot lip `brass`, `ink_outline` edges | a landscape tablet (screen 0.34 × 0.26) on a single slim stem and a flat base, tilted back 30°; a shallow brass-lipped pass slot (0.28 × 0.10) on the base in front of the stem; a cable socket on the back of the base. It must not read as floor 2's `guest_monitor` (no box housing, no teal) | origin at the base centre; `Model`; `CountPlate` (Node3D at `sign_in_kiosk_screen_anchor` (0, 0.30, -0.01), turned 30° back) with `Text` (Fredoka bold, cream #f4ecd8, `font_size` 128, `pixel_size` 0.0022, "0"; digit about 0.27 m placed, about 14 px); `Title` (Fredoka bold, cream, `font_size` 64, `pixel_size` 0.0012, "SIGN IN") at `sign_in_kiosk_title_anchor` (0, 0.45, -0.05); `DropSpot1`-`3` at `sign_in_kiosk_drop_1`-`3_anchor` (-0.08 / 0 / 0.08, 0.02, 0.07), face up; `sign_in_kiosk_cable_anchor` (0, 0.02, -0.12). No collision |
| `guest_pass.glb` / `.tscn` | PRP-01 variant, needed | one guest's sign-in pass | 0.10 × 0.006 × 0.10 (0.15 placed) | `paper_warm` card, `kraft_dark` edge, `screen_dark` QR square (0.06) | a **square** cream pass with rounded corners, a large dark QR square and a punched hole; square, small and dark-marked so it cannot be mistaken for a badge (teal, oblong, clip) or a sign-in card (kraft-edged sheet) | origin at the base centre; `Model` only, face up; no `Text`, no collision. Fallback if there is no time: reuse `visitor_token.tscn` and label it "Sign-in Ticks" |

Existing pieces reused: `registration_desk`, `form_tray`, `form_token`, `badge_stand_4`, `badge_token`, `paper_stack`, `file_folder`, `storage_shelf`, `coat_stand`, `floor_planter`, `floor_lamp`, `rug`, `visitor_chair`, `filing_cabinet`, `cardboard_box`, `floor_spill`, `wet_floor_sign`, `pip`. **Freed by r5:** `snapshot_camera` (its only user), plus `visitor_sheet` and `visitor_token` on this floor (still used on floor 1). The optional r4 `desk_phone` is dropped.

### Props test (r5)

Rewrite `test_floor_03_props.gd`: no `snapshot_camera`, `office_desk`, `office_chair`, `visitor_sheet` or `numeric_counter`; exactly one `copier_sorter` at (0, 0, -4.65) × 1.5; exactly three `copy_sheet`s named `GuestCounter`, `VisitorCounter`, `CardCounter` at the bin anchors, with `Text` "0" and `Caption` QUEUE / LOG / CARDS in that left-to-right order; one `sign_in_kiosk` named `VisitorTray` with `CountPlate/Text` "0" and three `DropSpot`s; the three tokens with `endless_supply`; `interactive_objects` holds exactly the 9 paths; the three `registration_desk`s are identical in scale and their holders and supplies sit at local x ∓0.48; both count-plate overrides at scale 0.875; only the kiosk screen, the two count plates and the three sheets show digits; the lift-to-kiosk line crosses the spill or sign; no chair behind the sign-in desk; the copier top under 1.44 and its back at least 0.05 m off the wall; every box inside the usable area, the lift landing clear, no overlaps except the sign in the spill and the front panels with their desks or the copier; Pip at (0.75, 0, 2.6).

### Lore for `floor-challenge-guide.md`, floor 3 (r5, applied 2026-12-28)

Code blocks and expected results stay the same. Applied to the challenge guide and the asset guide on 2026-12-28, with the floor-checker's r5 rewordings: the C2 and C3 Steps also name the bins, Pip's C1 "Two counters, two numbers" becomes "Two numbers, one copy", and Ana's phone call in the C1 story is cut. Ana is not in the room and the nook has no phone. Text:

- **Objective (user, 2026-12-28):** "Copy each count while the live numbers keep changing." (was "Save an intake snapshot while the live visitor count changes."; the coordinator sets the same string in `floor_03.tres`)
- **C3 Story:** "…The log copies the queue, then one of them is called in." (was "The log takes a snapshot of the queue")
- **C3 Pip, on RUN, right:** "The copy remembers the two who were waiting, and the queue shows the one still here." (was "The snapshot remembers…"). "snapshot" now appears only in the code, the variable name and the expected result
- **Props:** "Sign-in kiosk with guest passes, card tray with fresh pack, waiting hooks with badges, a photocopier with three sorter bins (QUEUE, LOG, CARDS)."
- **Obstacle:** "A coffee spill and its wet-floor sign block the direct path to the sign-in desk. Walk round them."
- **Story, The Copy Point** (replacing the camera sentences): "Upstairs from reception, in a quiet nook, ByteWorks keeps its visitor log. Down on floor 2 the counters change all day, and each new number wipes out the last. That's fine at the front desk, but the office also needs a record of how things stood at a moment in time. The nook does this with its photocopier. The sign-in kiosk is wired to it, and its sorter has a bin for each count: the queue, the log and the card stock. Press a bin and the copier prints that count on a sheet, once. The sheet keeps the number while the live count moves on. Someone knocked a coffee over on the way in this morning, so the direct path to the desk is wet; walk round the spill and its sign. Pip has come up to help you set the log up."
- **Pip's rule:** "A photocopy, not a live feed. The copy keeps the number the count had when you pressed Copy."
- **C1 Pip:** "Tap four guest passes on the kiosk, then press the LOG bin on the copier to print a copy. Then tap two more. The copy should stay at four."
- **C1 Pip, wrong:** "copy = signed happened while signed was still 4. Did the sheet change when the kiosk did? It can't."
- **C1 Steps:** "Tap four passes on the kiosk, press the LOG bin, tap two more. Run and compare."
- **C2 Pip:** "Three cards in the stock tray. Press the CARDS bin to copy that number, then two cards from the fresh pack bring it to five. The copy keeps the morning's three."
- **C3 Pip:** "Two badges on the waiting hooks. Press the QUEUE bin for the log, then call one in. The queue drops to one, and the copy still says two."
- **C3 Pip, wrong:** "If the copy followed the queue down to 1, it isn't a copy. Check when you pressed the bin."
- **C4 Steps:** "Act out all three lines at the kiosk and the LOG bin. Run and compare the kiosk with the copy. Explain why the intake value stayed at seven."
- **Asset guide, floor 3 row (`floor-asset-guide.md`):** replace the snapshot-camera note with: "**Godot label variant:** one `copier_sorter` (UI-02 / copier variant) with three `copy_sheet`s, one per bin (QUEUE, LOG, CARDS); each sheet shows the number it copied. Revision 5 ("The Copy Point"): three identical `registration_desk` stations, each a holder and an endless supply: the sign-in kiosk (`sign_in_kiosk`, `guest_pass`) wired to the copier, the card stock (`form_tray`, `form_token`) by the records, and the waiting hooks (`badge_stand_4`, `badge_token`) by the lift. Decor adds a coat stand, an archive `storage_shelf` and a third planter. Floor 14's copier stays a separate unique model."

### Decisions and open questions (r5)

| Topic | Recommendation |
| --- | --- |
| Sign-in | **(b), the kiosk, with pass-tap sign-in** (no code). Ask the user to accept two actions per guest (pick up a pass, tap it on the kiosk). If they insist on one bare tap, it costs about 30 lines plus an undo control that no guide has |
| Focus | **the copier**; the clerk chair goes |
| Bin order | QUEUE, LOG, CARDS left to right, matching the stations. The user named them LOG, CARDS, QUEUE; confirm the order |
| Pip's rule wording | **Decided (user, 2026-12-27):** "A photocopy, not a live feed. The copy keeps the number the count had when you pressed Copy." Applied to the challenge guide 2026-12-28 |
| Story title | **Decided (user, 2026-12-27):** "The Copy Point". Applied to the challenge guide 2026-12-28 |
| Count plates | override the scale on floor 3 only (needs `[editable path]` on `GuestTray` and `CardTray`). Changing `form_tray.tscn` and `badge_stand_4.tscn` instead would also enlarge floor 2's plates; ask the floor 2 owner first |
| Plate size versus "40 %" | the brief says about 40 % bigger and at least 14 px. 40 % only reaches about 11 px at the overview; 14 px needs 75 % (scale 0.875). Recommend 0.875; fall back to 0.7 if the render looks heavy (still about 22 px at the follow camera) |
| Coat stand colours | its coats are sage and terracotta; terracotta is off the floor's theme. Override the terracotta coat with the floor's `cloth_cream_linen` |
| Unused assets | `snapshot_camera.glb`/`.tscn` will have no user. Keep it until the user decides; do not delete it in this build |
| No in-game reset | `reset_room_objects` is only called from tests, so the challenges run one after another on the same counts. The walkthrough works that way (C4 starts at 6) |
| Bin aim | 0.51 m panels; widen the copier to 1.20 native if playtesting finds them fiddly |

## Revision 4 (built 2026-12-27): "The Snapshot", playable nook

**The user (2026-12-27):** "redesign floor 3 that matches with the lore." Approved and built the same day.

**Build notes (set-dresser, 2026-12-27).** Built as specified, with these differences: no `DeskPhone` (optional, skipped); the visitor log stays on the ledge (the `office_desk` ledge top runs z 0.091 to 0.409, so the sheet's 0.105 to 0.394 fits and the fallback was not needed); `snapshot_camera.tscn`'s `Text` uses `pixel_size` 0.0011 (the spec's 0.0018 overflowed the window, asset-reviewer fix), and both its labels use bold Fredoka, as `guest_monitor` does, because the regular weight read thin on the print; the front panels are 0.44 (log desk) and 0.46 (registration desks) native wide, centred on each piece, flush with the desk front.

### Story (r4)

**Upstairs from reception, ByteWorks' quiet sage nook keeps the visitor log: arrivals step off the lift past a coffee spill and its yellow sign, hang a waiting badge on the hooks by the lift and sit to wait, the clerk's log desk under the floor board takes a sticker on the visitor log for every guest signed in, the fresh packs of sign-in cards are stocked on a desk by the filing cabinets, and beside each of the three holders an instant camera takes the nook's "photo, not a live feed": one print per press, which keeps its number while the live count moves on.**

Accent: **sage green** (`paint_sage_accent` #789278), now three times on purpose: the sign-in rug under the waiting hooks, the filing cabinets, and the front band of the three snapshot cameras. The cameras' sage band is how the player learns "sage = the copy". Yellow stays on the wet-floor sign only.

Every changing value has exactly one home that shows it:

| Variable (guide) | Home | Shown by |
| --- | --- | --- |
| `signed` (C1), `visitors` (C4) | `LogDesk/VisitorTray`, floor 1's sign-in sheet (`visitor_sheet`), one tick sticker per guest | its `CountPlate` (`visitors`) |
| `copy` (C1), `intake` (C4) | `LogDesk/VisitorCounter`, a snapshot camera | the number on its print |
| `stock` (C2) | `Stock/CardTray`, a card in-tray (`form_tray`) of blank sign-in cards | its `CountPlate` (`cards`) |
| `saved` (C2) | `Stock/CardCounter`, a snapshot camera | its print |
| `queue` (C3) | `Queue/GuestTray`, the four waiting hooks (`badge_stand_4`), one waiting badge per visitor in line | its `CountPlate` (`guests`) |
| `snapshot` (C3) | `Queue/GuestCounter`, a snapshot camera | its print |

Nothing else in the room shows a number. The tokens carry no digits, the prints start at "0", and the r3 `numeric_counter`s and the three blank cards on the table are gone.

### How the room tells "The Snapshot" (r4)

| Lore beat (`floor-challenge-guide.md`, Floor 3) | In the room |
| --- | --- |
| A quiet nook upstairs from reception that keeps the visitor log | the log desk stays on the centre line under the board; the visitor log (floor 1's sign-in sheet, carried up) sits on its ledge |
| Intake counters copy a value once, and the copy stays put | a snapshot camera stands right of every holder. Using it prints the holder's value at that moment; the print does not follow later changes |
| "Copying takes a photo, not a live feed" (Pip) | the copy is literally a photo print with the number in the picture window |
| The coffee spill on the way in; go round on the dry strip | `Spill` and `WetFloorSign` unchanged (r1 position); the visitor log is now the nearest holder to the spill, so every straight line from the lift to it crosses the spill or the sign |
| Pip has come up to help | Pip stands right of the RUN console, as on floor 1 |
| Ana phones up from reception | a desk phone (decor, missing model) on the log desk's back strip, left of the paper stack. Ana stays on floor 2 |
| C2 sign-in cards on a shelf, a fresh pack arrives | the card stock desk by the records cabinets: an in-tray of cards (the "shelf") with the fresh pack (endless) beside it |
| C3 visitors waiting to be logged, one called in | the waiting hooks by the lift, with two waiting chairs behind them: hang a badge per waiting visitor, take one off when they are called in |

### Brainstorm: four ways to make the copy physical

| # | Option | How it copies | Camera readability | Lore fit | R1-R10 | New code and models | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A | **Instant snapshot camera with its print** | use the camera: the print in its top slot shows the holder's value now, and keeps it | good. The print stands upright facing +Z, 0.30 × 0.36 m placed, with a dark picture window and a cream digit; one per station, right beside the number it copied, so "6 vs 4" reads side by side | **best.** Pip's rule is "a photo, not a live feed"; a print cannot change after it is taken | R4 each copy belongs to its holder; R8 the sage band repeats three times; R7 three small pieces, no look-alike | the existing mirror path (`<kind>_counter` checks `<kind>s` and writes it once). One required line (reset); one new model | **recommended** |
| B | Carbon-copy log book | writing in the book makes a copy underneath | poor: flat, white on white, and no digit to read at 21 m | **wrong concept:** a carbon copy follows every stroke, which is a live feed | R10 fails | a new model and new code (no existing path writes two homes at once) | rejected |
| C | Number stamp and intake card | stamp the live number onto a card, which stays on the spike | fair: a small card | good ("intake card") | **R7 fails:** a stamped card looks like the sign-in cards, a counted prop | a stamp and a card-spike model, same mirror path | rejected |
| D | A second `numeric_counter` captioned COPY (r3) | type the value | good | weak: typing is not copying, and nothing stops the player typing 6 | R9 weak | none | rejected: it is what the user found missing |

**Recommendation: A.** It is the only option where the object itself says "copy once". It also reuses generic code that lost its only user when floor 2 dropped `ChairCounter` (r4 there).

### Why three stations, not one shared pair

Eight variable names over four challenges. One shared LIVE/COPY pair (r3) is the least clutter, but it gives the card stock, the fresh pack and the queue no home, which is the user's complaint. Eight homes (one per name) would be clutter (R7) and would split C1 and C4, which count the same thing (guests signed in). The middle way is **three live homes, one per thing the lore counts** (visitors signed in, cards in stock, visitors waiting), **each with its own camera**:

- the live number and its copy sit side by side, so after RUN the player compares two neighbours, never two ends of the room;
- the mirror path ties a camera to one variable by its name (`visitor_counter` copies `visitors`), so a shared camera would need new code;
- each station is three pieces on one surface, the same rhythm in three zones, like floor 2's counter front.

C1 and C4 share the visitor log and its camera. The log and sidebar print the home's variable (`visitors`, `cards`, `guests`); the code panel shows the challenge's names (see Decisions).

### Challenge walkthrough (r4)

All three stations start empty: plates "0", prints "0", supplies full. RUN is the shell's `RunConsole` at (0, 0, 2.1).

| Challenge | Step | Object | Code path | Starting state |
| --- | --- | --- | --- | --- |
| obstacle | from the lift, walk round the front of the spill and the sign to the log desk | `Spill/FloorSpill`, `Spill/WetFloorSign` | none (collision) | always there |
| C1 `signed = 4` | take a sticker from the pad, put it on the log; four times | `LogDesk/VisitorToken` (endless), `LogDesk/VisitorTray` | existing token and tray code: `_use_token`, `_use_tray`, `_add_copy_to_tray`, `_apply_value_display` | sheet empty, plate "0" |
| C1 `copy = signed` | use the camera beside the log | `LogDesk/VisitorCounter` | existing mirror branch of `_use_counter_display`: writes `visitors` (4) to its `Text`, logs "Visitor Snapshot checked └── visitors = 4" | print "0" |
| C1 `signed = 6` | two more stickers | token, tray | existing | plate 6, print stays 4 |
| C2 `stock = 3` | take a card from the fresh pack, put it in the card tray; three times | `Stock/CardToken` (endless), `Stock/CardTray` | existing token and tray code | tray empty, plate "0" |
| C2 `saved = stock` | use the stock camera | `Stock/CardCounter` | existing mirror branch (`cards`) | print "0" → 3 |
| C2 `stock = 5` | the fresh pack: two more cards | token, tray | existing | plate 5, print stays 3 |
| C3 `queue = 2` | hang two waiting badges on the hooks | `Queue/GuestToken` (endless), `Queue/GuestTray` | existing | hooks empty, plate "0" |
| C3 `snapshot = queue` | use the queue camera | `Queue/GuestCounter` | existing mirror branch (`guests`) | print "0" → 2 |
| C3 `queue = 1` | one is called in: use the hooks empty-handed (takes the last badge), then put it back on the supply | tray, token | existing (`_use_tray` take-back, `is_object_aimable` return) | plate 1, print stays 2 |
| C4 `visitors = 7`, `intake = visitors`, `visitors = 9` | the visitor log again: build to 7, use the camera, add 2; Pip asks why the intake stayed 7 | visitor station | existing | after a reset: "0"; without one, the C1 state (the player adds or takes stickers to reach 7) |
| RUN | press after each step | `RoomShellArched/RunConsole` | existing | - |

Using a camera again re-copies, which is the same as running `copy = signed` again; Pip's wrong-answer lines cover a copy taken at the wrong time. Nine stickers is exactly the sheet's 3 spots × 3 layers, so C4's 9 is fully visible.

### Code change (gameplay-engineer, needs the user's approval)

**Required, generic, 2 lines** in `features/world/scripts/concepts/room_concept_actions.gd`, `reset_room_objects`, after `_concept_registry.reset_all_concepts()`:

```gdscript
for counter_id: StringName in _counter_mirror_keys:
    _set_counter_label_text(_get_visual_node(counter_id), "0")
```

Today a reset only clears `NumericCounter` labels and the `chairs` mirror, so a print would keep its old number after a reset. `_counter_mirror_keys` holds every named counter, so this also clears a typed counter's label (floor 2's `GuestCounter`), whose concept the reset already sets to 0. `sync_chair_props` runs earlier in the reset and is unaffected.

**Recommended, 1 line**, in the mirror branch of `_use_counter_display`, after `var value := ...`: `_concept_registry.perform_player_action(counter_id, ACTION.SET_VALUE, value)`. It stores the copy in the camera's own concept so a later RUN check can read it from `capture_state_table()`. Nothing reads it yet, so it can wait.

No other code: classification already makes `VisitorToken`/`CardToken`/`GuestToken` tokens, the `*Tray`s trays and the `*Counter`s mirror displays (`set_counter_value` refuses mirrors, so the typed prompt never opens on a camera). `_update_display_counters` only touches nodes named `NumericCounter`, and no node on floor 3 has that name, so nothing else writes a print.

**Unit test** (`test_room_concept_actions.gd`): bind a `visitor_tray`, an endless `visitor_token` and a `visitor_counter` with a `Text`; place 4, use the counter → "4"; place 2 → tray "6", counter still "4"; reset → counter "0".

**Fallback if not approved:** build it anyway. Only the reset leaves a stale print, and the next camera press corrects it.

### Zones (r4)

| Zone | Job | Anchor | Contents |
| --- | --- | --- | --- |
| 1 Arrival and queue (left) | step off the lift and wait to be logged; C3 | the sage rug under the queue desk | rug; `QueueDesk` (`registration_desk`, sage end on -X) with the waiting hooks, queue camera and badge supply; the two r3 cream waiting chairs behind it; the floor lamp; corner planters (r3) |
| 2 Log desk (centre, focal) | the visitor log; C1 and C4; the spill beside it | the log desk under the floor board | desk, clerk chair; visitor log, its camera and the sticker pad on the ledge; paper stack and desk phone on the top; spill and wet-floor sign |
| 3 Records and card stock (back right) | where the cards are kept; C2 | the sage filing cabinets | cabinets with folder and papers (r3), archive box (r3); `StockDesk` (`registration_desk`) in front with the card tray, stock camera and fresh pack |
| 4 RUN (front centre) | run and check | the RUN console | Pip; the floor lamp and a planter close the front-right corner |

### Top-down plan (r4)

One character is 0.25 m; x from -7.15 (left) to 7.15, each row's z on the right. Back wall at the top. `:` outlines zones.

```text
=====bbbbbbbbb=======BBBBBBBBBBBBBBBBBB=========mmmmmm=====   z -5.12
| PPP                                    xxx FFFFFFF      |   z -4.88
| PPP                                    xxx FFFFFFF      |   z -4.62
| PPP                                    xxx FFFFFFF      |   z -4.38
|                                              :::::::::::|   z -4.12
w ::::::::::::::::                         :::::        :|   z -3.88
wh:              :                         :            :hw   z -3.62
wh:~~~~~~~~~~~~~~:                         :TTTTTTTTTTT :hw   z -3.38
wh:~~~LL~~~~~~~~~:                         :TttTcTTfTTT :hw   z -3.12
wh:~~~LL~vvv~vvv~:                         :TTTTTTTTTTT :hw   z -2.88
wh:~~~~~~vvv~vvv~:          ooo            ::::::::::::::w   z -2.62
wh:~~~~~~vvv~vvv~:          ooo                         |   z -2.38
wh:~~~~~~~~~~~~~~:          ooo                         |   z -2.12
wh:~~~~~~~~~~~~~~:       :::::::::::                    w   z -1.88
wh:~~~QQQQQQQQQQ~:       :DDDDDDDDD:                    hw   z -1.62
| :~~~QhhhQcQgQQ~:       :DDpDsDDDD:                    hw   z -1.38
| :~~~QQQQQQQQQQ~:   %%%%:DDDDDDDDD:                    hw   z -1.12
| :~~~QQQQQQQQQQ~:   %%%%:DlDDcDDkD:                    hw   z -0.88
| :~~~~~~~~~~~~~~:   %%%%:DDDDDDDDD:                    hw   z -0.62
| ::::::::::::::::   %%%%:::::::::::                    hw   z -0.38
|                    %%%%                               hw   z -0.12
E >>>>>              %!!%                               hw   z  0.12
E >>>>>              %!!%                               hw   z  0.38
E >>>>>                                              LL hw   z  0.62
E >>>>>                                              LL hw   z  0.88
E >>>>>                                                 hw   z  1.12
E >>>>>                                                  |   z  1.38
E >>>>>                                                  |   z  1.62
|                                                        |   z  1.88
|                           RR                           |   z  2.12
|                           RR                          hw   z  2.38
wh                             ii                       hw   z  2.62
wh                                                      hw   z  2.88
wh                                                      hw   z  3.12
wh                                                      hw   z  3.38
|                                                        |   z  3.62
| PPP                                              PPP   |   z  3.88
| PPP                                              PPP   |   z  4.12
|                                                        |   z  4.38
```

| Mark | Meaning |
| --- | --- |
| `=` `\|` `w` `h` | walls, windows, heater cabinets |
| `B` `b` `m` | floor board; banner and clock; lobby emblem |
| `E` `>` | lift; landing kept clear |
| `~` `L` `v` | zone 1: sage rug, floor lamp, two waiting chairs |
| `Q` `h` `c` `g` | zone 1: queue desk; waiting hooks (`GuestTray`), queue camera (`GuestCounter`), waiting-badge supply (`GuestToken`) |
| `D` `l` `c` `k` `o` `p` `s` | zone 2: log desk; visitor log (`VisitorTray`), visitor camera (`VisitorCounter`), sticker pad (`VisitorToken`); clerk chair; desk phone; paper stack |
| `%` `!` | spill; wet-floor sign |
| `F` `x` | zone 3: filing cabinets; archive box |
| `T` `t` `c` `f` | zone 3: card stock desk; card tray (`CardTray`), stock camera (`CardCounter`), fresh pack (`CardToken`) |
| `R` `i` | RUN console; Pip |
| `P` | `floor_planter` (two r3, one new front right) |

### Layout (r4)

Groups are scaled 1.5 (children local, multiply by 1.5 for world offsets). Every station runs **holder, camera, supply** from left to right, the camera always right of what it photographs. Each piece gets a floor-owned `Body/FrontCollision` panel across its own stretch of the surface front, as on floor 2, so it is picked face-on.

**Remove:** `LogDesk/LiveCounter` and `IntakeCounter` (and captions), `LogDesk/FileFolder`, `SignIn/SignInTable`, `SignIn/SignInCard1`-`3`, the whole `Waiting` group except its `FloorLamp` (rug, `ChairBack`, `ChairFront`, `SideTable`, `Magazines`). Rename `SignIn` to `Queue`.

| Group (world origin) | Piece | Scene | Asset ID | Purpose | Local position | World centre; footprint | Turn | Faces | Collision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `LogDesk` (0, 0, -1.25), keep | `Desk`, `ClerkChair` | as r3 | FUR-01 | focal point | as r3 | desk x -1.09 to 1.09, z -1.75 to -0.64 | 0° | +Z | yes |
| | `VisitorTray`, label "Visitor Log" | `visitor_sheet.tscn` | PRP-01 drop spot | `signed`/`visitors` home | (-0.45, 0.882, 0.25) on the ledge line | (-0.675, 1.32, -0.875); x -1.035 to -0.315 | 0° | +Z | panel only |
| | `VisitorCounter`, label "Visitor Snapshot" | `snapshot_camera.tscn` (missing) | UI-02 variant | `copy`/`intake` home | (0, 0.882, 0.25) | (0, 1.32, -0.875); x -0.195 to 0.195 | 0° | print +Z | panel only |
| | `VisitorToken`, label "Sign-in Stickers", `endless_supply = true` | `visitor_token.tscn` | PRP-01 | sticker pad | (0.45, 0.882, 0.25) | (0.675, 1.32, -0.875) | 0° | up | panel only |
| | `PaperStack` | as r3 | decor | the day's log sheets | (0.2, 0.623, -0.2) | (0.3, 0.93, -1.55) | 0° | up | no |
| | `DeskPhone` | `desk_phone.tscn` (missing) | decor | Ana's line from reception | (-0.35, 0.62, -0.2) | (-0.525, 0.93, -1.55) | 0° | +Z | no |
| `Queue` (-4.5, 0, -1.25), was `SignIn` | `Rug` | as r3 | decor, accent 1 | zone 1 anchor | as r3 | x -6.33 to -2.67, z -3.14 to -0.41 | 0° | - | no |
| | `QueueDesk` | `registration_desk.tscn` | FUR-01 variant | the waiting post | (0, 0, 0) | x -5.70 to -3.30, z -1.67 to -0.83, top y 0.90 | 0° | +Z, sage end -X | yes |
| | `GuestTray`, label "Waiting Hooks" | `badge_stand_4.tscn` | drop spot | `queue` home | (-0.48, 0.60, 0.05) | (-5.22, 0.90, -1.175); x -5.69 to -4.75 | 0° | +Z | panel only |
| | `GuestCounter`, label "Queue Snapshot" | `snapshot_camera.tscn` | UI-02 variant | `snapshot` home | (0, 0.60, 0.05) | (-4.5, 0.90, -1.175) | 0° | +Z | panel only |
| | `GuestToken`, label "Waiting Badges", endless | `badge_token.tscn` | PRP-01 | badge supply | (0.48, 0.60, 0.1) | (-3.78, 0.90, -1.10) | 0° | up | panel only |
| | `ChairLeft`, `ChairRight`, `FloorLamp` | as r3 | decor | the two waiting seats (the queue's story), lamp | as r3 | chairs z -2.86 to -2.11: 0.44 m behind the desk | 0° | +Z | yes |
| `Stock` (4.6, 0, -3.25), new | `StockDesk` | `registration_desk.tscn` | FUR-01 variant | the card stock station | (0, 0, 0) | x 3.40 to 5.80, z -3.67 to -2.83 | 0° | +Z | yes |
| | `CardTray`, label "Card Stock" | `form_tray.tscn` | drop spot | `stock` home | (-0.48, 0.60, 0.05) | (3.88, 0.90, -3.175); x 3.42 to 4.33 | 0° | +Z | panel only |
| | `CardCounter`, label "Stock Snapshot" | `snapshot_camera.tscn` | UI-02 variant | `saved` home | (0, 0.60, 0.05) | (4.6, 0.90, -3.175) | 0° | +Z | panel only |
| | `CardToken`, label "Fresh Pack", endless | `form_token.tscn` | PRP-01 | blank sign-in cards | (0.48, 0.60, 0.1) | (5.32, 0.90, -3.10) | 0° | up | panel only |
| `Records` (4.9, 0, -4.55), keep | cabinets, folder, papers, box | as r3 | decor, accent 2 | | as r3 | cabinets z -4.96 to -4.10; 0.43 m behind the stock desk | 0° | +Z | yes |
| `FrontRight` (0, 0, 0), new, scale 1 | `FloorLamp` (was `Waiting/FloorLamp`) | `floor_lamp.tscn`, scale 1.5 | decor | tall piece front right | (6.1, 0, 0.75) | x 5.82 to 6.38, z 0.47 to 1.03 | 0° | - | yes |
| | `CornerFrontRight` | `floor_planter.tscn` | decor | mirrors `CornerFrontLeft` | (6.2, 0, 3.85) | x 5.86 to 6.55, z 3.50 to 4.19 | 0° | - | yes |
| floor root | `Pip` | `pip.tscn`, scale 1.34 | character | Pip's host spot | (0.75, 0, 2.6) | right of RUN, as floor 1 | 0° | +Z | no |

`interactive_objects` holds exactly 9 paths: the three trays, three cameras and three tokens (RUN is added by the binder).

**Clearances.** Queue desk to lift landing 0.93 m (z -0.83 to 0.10); queue desk to spill 1.10 m; queue desk to the left heater cabinets 0.90 m; stock desk to the clerk chair 2.97 m and to the right heaters 0.80 m (a dead end against the wall, not a route); the dry strip (z 0.43 to 2.0) and the 0.24 m spill-to-desk gap are unchanged. The visitor log is the holder nearest the spill: the line from the landing's far corner (-5.45, 1.7) to its front (-0.675, -0.25) is at z 0.28 at x -1.98, inside the sign, so every lift-to-log line still crosses the spill or the sign. Nothing new overlaps a wall, a heater, a pilaster foot or another box (checked from the measured bounds above: `registration_desk` 1.60 × 0.56, `badge_stand_4` 0.63, `form_tray` 0.607, `visitor_sheet` 0.48, all × 1.5). About 82 % of the floor stays clear.

**Check before building:** the `office_desk` ledge depth under the 0.29 m `visitor_sheet` (the sheet spans local z 0.106 to 0.395; the desk ends at 0.409). If it overhangs the ledge, put the three log pieces on the top at local y 0.62, z 0.1 instead.

### Style check (r4)

| Rule | How the design meets it | Expected |
| --- | --- | --- |
| R1 Zones | four zones, each with one job and one anchor; three of them hold one station each | 5 |
| R2 Focal point | the log desk on the centre line under the board, its camera on x 0; the two side stations are lower (top 0.90) and off-axis | 4 |
| R3 Alignment | all turns 0°; the three stations share one holder-camera-supply rhythm at 0.45-0.48 spacing; the stock desk's x centre aligns with the cabinets' gap ±0.3 | 4 |
| R4 Grouping | each copy sits beside the value it copied; waiting chairs behind the waiting post | 5 |
| R5 Walkways | lift landing, dry strip and 0.9 m routes kept; leg room 0.44 m | 4 |
| R6 Balance | tall pieces: left lamp and planters, centre clerk chair, right cabinets, front-right lamp and planter (new) | 4 |
| R7 Restraint | nine small puzzle pieces, three per station; decor on the desk is two items; no card, badge or display look-alikes elsewhere; the r3 table cards and the waiting group are gone | 4 |
| R8 Palette | sage three times (rug, cabinets, camera bands); yellow only on the sign | 4 |
| R9 Storytelling | arrive, wait on the hooks, get logged, cards stocked by the records, and a camera that photographs each count | 5 |
| R10 Readability | every holder plate and print faces +Z with nothing between it and the camera; the prints are 0.30 × 0.36 m placed | 4 |

### Missing models (r4)

| Model | Kind | Purpose | Size (native, placed at 1.5) | Materials | Silhouette | Scene and anchors |
| --- | --- | --- | --- | --- | --- | --- |
| `snapshot_camera.glb` / `.tscn` | **interactive** (UI-02 variant), needed | the copy home: one press, one print | 0.26 wide × 0.40 tall (with print) × 0.20 deep | body `paper_warm` #f4ecd8, front band `paint_sage_accent` #789278, lens ring `brass` #c9a24a, lens `screen_dark` #2a2b26, `ink_outline` edges; print frame `paper_warm`, picture window `screen_dark` | a chunky instant camera on a short stand, lens turned toward -X (toward the holder on its left), with a square print standing up out of its top slot, facing +Z, its wide bottom chin like a Polaroid; must not read as a monitor or a display box | origin at the base centre; `Model`; `Text` (Fredoka, cream #f4ecd8, `font_size` 128, `pixel_size` 0.0018, text "0") 3 mm in front of the picture window centre; `Caption` (ink, `font_size` 64, `pixel_size` 0.0010, "COPY") on the print's chin; no collision (the floor adds the front panel). Export anchors `snapshot_camera_photo_anchor` and `snapshot_camera_caption_anchor` |
| `desk_phone.glb` / `.tscn` | decor, optional | Ana phones up from reception | 0.20 × 0.10 × 0.18 | `wood_ink_trim` body, `paper_warm` dial face, `cloth_sage` cord | a squat rotary desk phone with the handset on top | origin at the base centre; `Model` only, no collision. Without it, leave the spot empty |

All other pieces reuse existing scenes: `visitor_sheet`, `visitor_token`, `form_tray`, `form_token`, `badge_stand_4`, `badge_token`, `registration_desk`, `floor_lamp`, `floor_planter`, `pip`.

### Props test (r4)

Rewrite the r3 checks: no `numeric_counter`, no `record_card`, no low table; exactly one each of the nine puzzle pieces at their spots, the three tokens with `endless_supply`, each tray's `DropSpot`s and `CountPlate/Text` "0", each camera's `Text` "0" and `Caption` "COPY"; only those six labels show digits; `interactive_objects` holds exactly the 9 paths; the two `registration_desk`s and the office desk; the lift-to-`VisitorTray` line check (replacing the LIVE counter target); leg room 0.44 m; every box inside the usable area, the lift landing clear, no overlaps except the sign in the spill and the front panels with their desks; Pip at (0.75, 0, 2.6).

### Decisions and open questions (r4)

| Topic | Recommendation |
| --- | --- |
| Copy home | **A**, the snapshot camera, one per station |
| Code (needs approval) | the 2-line reset of mirror labels; the 1-line copy store optional |
| Log names differ from the guide's code | **Closed (2026-12-27, accepted by the user).** The log and sidebar show the tray kinds `visitors`, `cards`, `guests`; the code panel uses the guide's names (`signed`, `stock`, `queue`, `copy`...). No `variable_key` code |
| C3 "queue" shown with badges | waiting badges on hooks are the one existing pair that removes cleanly (take one off = called in). The badges are floor 2's model, so on floor 3 they read as visitor badges, which fits. **Recommendation:** keep |
| Guide wording | **Closed (2026-12-27).** The challenge guide's floor 3 section now names the room's props: the visitor log and stickers, the stock tray and fresh pack, the waiting hooks and badges, three snapshot cameras and their prints, and the spill with its wet-floor sign. Code blocks and expected results unchanged |
| Asset guide floor 3 row | update after the build: replace the "live and snapshot counters use the same display style" note with the snapshot camera |
| Reset between challenges | the walkthrough works with or without one; C4 starts from C1's 6 if there is none |
| Ana | stays on floor 2; only the desk phone hints at her call |
| R10 camera distance | still open from r3; the prints are the smallest digits in the room, so render them at the overview after the model lands |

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
