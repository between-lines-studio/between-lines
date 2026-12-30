# Floor 1: Guest Area, room layout

| Detail | Value |
| --- | --- |
| Scene | `features/gameplay/scenes/levels/floor_01_guest_area.tscn` |
| Room shell and lighting | `room_shell_lounge.tscn` (`RoomShellLounge`), `lighting_golden.tscn` (`LightingGolden`), `PreviewCamera` |
| Theme | `features/world/resources/office/themes/floor_01_guest_area.tres` (walls cream #e8ddc8, tiles warm terracotta, trim sage #789278) |
| Concept | Variables and assignment |
| Status | **Revision 14: Built** (2026-12-27), with the straight hand-out counter amendment and the fix round (welcome mat moved off the spawn point, plant tables centred on RUN). The Director was removed from the floor by the user (2026-12-27); Pip hosts alone. Revisions 10-13 are built. Of revision 13's five models, `refreshment_station`, `guest_armchair`, `coat_stand` and `brochure_stand` are placed on floor 1; `welcome_sign` is not (the welcome mat replaced it in revision 14) |
| Revision 14 | The user: "remove the director cubicle since its a guest area. also add more furnitures since the cubicle is gone, you can change the position of registration counter and the trays in floor 1". The cubicle goes; the Director stands in the back right beside a new ByteWorks showcase (a tower model and a bookcase). It also folds in the room-critic's required fixes on the revision 13 build (R2, R3, R6, R10 scored 3): a "WELCOME" entrance mat replaces the unreadable A-frame, two lamps frame the registration station, the lounge rug's cream border is toned down, the cloakroom gets a mat and one shared axis, and two plant tables fill the empty front. The registration station, hand-out counter, trays and supplies **stay where they are** (see Decisions). No interactive node changes name, path, position or behaviour |
| Floor manager | **none since revision 14:** the user removed the Director from the floor (2026-12-27). Pip hosts the guest area alone; the Director's lines in the challenge guide moved to Pip |
| Player | the Operations Manager (`operations_manager.tscn`, node `OperationsManager` at the floor root) starts at the lift landing (-6.2, 0, 0.5), just left of the welcome mat; scale 1.34, `walk_speed` 1.85, `walk_animation_speed` 2.45, `collide_with_world` on, so the shell walls, the planters and the props stop it |
| Coworker | Pip (`pip.tscn`, node `Pip` at the floor root) hosts the guest area: gives the floor's requests and checks each RUN. Stands just right of the RUN console at (0.72, 0, 3.4), scale 1.34, with the scene's small 0.1 m stroll, no collision and no part in the challenges. **No receptionist:** guests sign themselves in; Ana works on floor 2 |
| Test | `features/world/tests/unit/objects/test_floor_01_props.gd` (counts, positions, labels, prompts, the lift gap, chair facings and visibility, collision bounds and overlaps; run by hand) and `features/world/tests/unit/test_room_concept_actions.gd` (the interactions) |

### Revision history

| Revision | What it did | State |
| --- | --- | --- |
| 1-8 | first layouts, token kinds, tray letters, registration screen (see git history of this file) | superseded |
| 9 | registration at the lift; the hand-out counter joins it in an L; trolley across the left lift door (0.82 m left at the right door) | built |
| 10 | the screen itself does the C1 check; a badge stand and a sign-in sheet replace the trays | built |
| 11 | one endless `BadgeToken` and one endless `VisitorToken` replace the six loose pieces; placed pieces fill the three drop spots, then stack three deep | built |
| 12 | one chair shows at the start and the player sets out up to eight; the rug is 1.18 times deeper | built |
| 13 | guest-area dressing: refreshment station, welcome sign, cloakroom, low table, second lounge lamp; the counted chairs become cushioned `guest_armchair`s | built; critic average 3.5 |
| 14 | this spec: cubicle removed, Director standing, showcase, critic fixes | built |
| 14 amendment | the hand-out counter turns to run side to side, in one straight run with the station | built |

## Revision 14 amendment: straight hand-out counter (Approved)

**The user (2026-12-27):** "fix the office desk on floor 1, its hard to pick up and put items since they are position vertically". The hand-out counter (`Reception/OfficeDesk`) ran front to back, so the badge stand, badges, sign-in sheet and stickers stood in a line going away from the camera: the stand could not be picked from the pocket at all, and each piece was reached from the side, often through its neighbour.

**The change.** The hand-out counter turns to 0° and joins the station's right end in one straight run facing the camera, 4.8 m long. The run moves 1.35 m left so its right end keeps a 1.5 m route to the lounge. On the counter, the four pieces stand **side by side** along its front, left to right: badges, badge stand, sign-in sheet, stickers (fix round 2 swapped the first two; see below). Each has its own floor-owned selection panel across its own stretch of the counter front, so the player reaches every piece face-on from the front, and nothing stands in front of anything else.

**Why side by side, not each supply in front of its holder:** with the supply in front, a player holding a badge and facing the stand faces the supply first, which is the same problem in a shorter line. Side by side, each piece owns its own stretch of the counter front. Each holder still has its supply right beside it.

**This supersedes**, for these groups only, the Layout rows, the walkthrough positions and "How things are selected" below. It also overrides the fix round's move of `LampLeft`: both registration lamps move with the station.

| Group (world origin) | Piece | Local position | World centre | Turn | Notes |
| --- | --- | --- | --- | --- | --- |
| `Register` (**-4.5**, 0, -0.95), was (-3.15, 0, -0.95) | `RegistrationDesk` | (0, 0, 0) | x -5.7 to -3.3, z -1.37 to -0.53 | 0° | unchanged inside the group |
| | `GuestCounter` | (0.2, 0.6, 0) | (-4.2, 0.90, -0.95) | 0° | its front panel now spans x -5.7 to -3.525 |
| | `NumericCounter` | (0.5, 0.856, 0.044) | (-3.75, 1.284, -0.884) | 0° | |
| `Reception` (**-2.1**, 0, -0.95), was (-1.53, 0, -0.17) | `OfficeDesk` | (0, 0, 0) | x -3.3 to -0.9, z -1.37 to -0.53; meets the station flush at x -3.3 | **0°** (was -90°) | sage end on the left, against the station; faces +Z |
| | `BadgeTray` | (**-0.265**, 0.602, **0**) (fix round 2; was -0.535) | (-2.4975, 0.903, -0.95) | 0° | right of the badges, beside the sheet. Was (0, 0.602, -0.62) before the amendment |
| | `VisitorTray` | (**0.265**, 0.60, **0**) | (-1.7025, 0.90, -0.95) | 0° | was (0, 0.60, 0.20) |
| `TokenSupply` (**-2.1**, 0, -0.95), was (-1.53, 0, -0.17) | `BadgeToken` | (**-0.665**, **0.602**, **0**) (fix round 2; was -0.135, 0.60) | (-3.0975, 0.903, -0.95) | 0° | endless; at the counter's left end, on the sage inlay (hence y 0.602). Was (0, 0.60, -0.285) before the amendment |
| | `VisitorToken` | (**0.665**, 0.60, **0**) | (-1.1025, 0.90, -0.95) | 0° | endless; right of the sheet, at the run's right end. Was (0, 0.60, 0.50) |
| `RegisterLamps` (**-4.5**, 0, -1.7), was (-3.15, 0, -1.7) | `LampLeft`, `LampRight` | (-0.9, 0, 0), (0.9, 0, 0) (fix round 3 restored -0.9; fix round 2 had -0.7) | (-5.85, 0, -1.7) and (-3.15, 0, -1.7) | 0° | frame the station symmetrically about x -4.5; the right lamp stands behind the joint of the two desks |

Native footprints on the counter top (1.60 wide, x ±0.80), after fix round 2: badge -0.73 to -0.60, stand -0.505 to -0.025, sheet 0.025 to 0.505, sticker 0.596 to 0.735 (its tail reaches 0.586). The gaps are 0.095, 0.05 and 0.081, so no piece's bounds touch another's. The drop spots (`DropSpot1`-`3` in the holder scenes), the endless supplies, the count plates, the prompts and `interactive_objects` do not change.

**Selection panels.** Replace the side panels (`LeftCollision`, `RightCollision`) under each piece's floor-owned `Body` with one `FrontCollision`. The four panels sit just in front of the counter's front face (native z 0.28), below its top, and split the front into four stretches with 0.01 gaps. All values are local to the piece, in the group's native units:

| Piece | `Body` child | Position | Box size | Front stretch (counter-local x) | Placed width |
| --- | --- | --- | --- | --- | --- |
| `BadgeToken` | `FrontCollision` | (0, -0.32, 0.29) | 0.26 × 0.5 × 0.02 | -0.795 to -0.535 (world x -3.2925 to -2.9025) | 0.39 m |
| `BadgeTray` | `FrontCollision` | (0, -0.32, 0.29) | 0.52 × 0.5 × 0.02 | -0.525 to -0.005 (world x -2.8875 to -2.1075) | 0.78 m |
| `VisitorTray` | `FrontCollision` | (0, -0.32, 0.29) | 0.52 × 0.5 × 0.02 | 0.005 to 0.525 | 0.78 m |
| `VisitorToken` | `FrontCollision` and `EndCollision` | (0, -0.32, 0.29) and (0.145, -0.32, 0) | 0.26 × 0.5 × 0.02 and 0.02 × 0.5 × 0.56 | 0.535 to 0.795, plus the run's right end | 0.39 m, plus 0.84 m on the end |

Two new box shapes replace `BoxShape3D_tray_side` and `BoxShape3D_supply_side`: 0.52 × 0.5 × 0.02 and 0.26 × 0.5 × 0.02, plus the end box. The monitor's own front panel ends at x -3.525 and the counter's first panel (the badge supply's) starts at -3.2925. Each piece keeps the panel it had, so the shapes do not change; only the pieces' positions do.

**Selection estimate**, in m² of floor from which each piece can be picked (8 facing directions; estimated from panel widths and a reach of about 0.6 m in front of the counter, not yet measured):

| Piece | Before (r10-r14) | Amendment, from the front | From behind the counter (floor-checker, nearest-piece fallback; harmless) |
| --- | --- | --- | --- |
| Registration screen | x -4.2 to -2.3 along the front | about 1.2 (2.18 m of front) | - |
| `BadgeTray` (stand) | 0 from the pocket; 0.62 from the east, 0.83 from behind | about 0.55 | about 0.40 |
| `BadgeToken` | 0.29 from the pocket, 0 to 1.03 from the east | about 0.30 | about 0.01 |
| `VisitorTray` (sheet) | 0.77 from the pocket, 0.75 from the east | about 0.55 | about 1.16 |
| `VisitorToken` | 0.05 to 1.36, depending on side | about 0.30, plus about 0.45 from the run's right end | about 0.82 |

Every piece is now reached face-on from the one place the player already works, the front of the run. The narrowest targets are the two supplies (0.39 m of front each, about the player's width). If the floor-checker finds them fiddly, widen them by shortening the holders' panels; the holder bounds allow down to 0.50.

**Count and routes.**

| Check | Result |
| --- | --- |
| Count in view | the count module is at (-3.75, 1.28, -0.88), just left of the badges, which now start the counter, and still faces +Z. From the chairs it is 1.35 m further left, so it stays under the open task panel as before |
| Lift landing | the run's left end (x -5.7) is behind the landing (z -0.53 and back). The trolley (z 0.98) to the run's front leaves 1.51 m at x -5.7 to -5.18; the snake planter is 0.72 m away |
| Route to the lounge | the run's right end (x -0.9) to chair spot 1 (x 0.62): 1.52 m; to `FloorLamp2` (x 0.665): 1.565 m |
| Route past RUN | the run's front (z -0.53) to RUN (z 2.58): 3.1 m. The fix round's `FrontPlants` (tables at x -3.5 and 2.5, z 2.9) are unaffected |
| Behind the run | the strip to the cloakroom mat (z -2.42) is open apart from the two lamps; `LampLeft` (x -6.135 to -5.565) and `LampRight` (x -3.435 to -2.865) stand 0.045 m behind the desks (fix round 3) |
| Welcome mat | flat, in front of the run; the fix round's move off the spawn point does not touch the run |
| Overlaps | the two desks meet flush at x -3.3, like the old L at x -1.95; the new panels touch only their own desk front, which `ALLOWED_OVERLAPS` already allows (`Reception/OfficeDesk+...`) |

**Props test changes** (`test_floor_01_props.gd` `POSITIONS`):

| Path | Old | New |
| --- | --- | --- |
| `Props/Register/GuestCounter` | (-2.85, 0.90, -0.95) | (-4.2, 0.90, -0.95) |
| `Props/Register/NumericCounter` | (-2.40, 1.284, -0.884) | (-3.75, 1.284, -0.884) |
| `Props/Reception/BadgeTray` | (-1.530, 0.903, -1.1000) | (-2.4975, 0.903, -0.95) (fix round 2; the amendment had -2.9025) |
| `Props/Reception/VisitorTray` | (-1.530, 0.900, 0.1300) | (-1.7025, 0.900, -0.95) |
| `Props/TokenSupply/BadgeToken` | (-1.530, 0.900, -0.5975) | (-3.0975, 0.903, -0.95) (fix round 2; the amendment had (-2.3025, 0.900, -0.95)) |
| `Props/TokenSupply/VisitorToken` | (-1.530, 0.900, 0.5800) | (-1.1025, 0.900, -0.95) |

### Fix round 2 (approved, built amendment)

The floor-checker's selection probe and the room-critic's last R10 note, plus the user's removal of the Director.

1. **Badges before the stand.** The player cannot select the kind they are holding, so right after taking a badge at the old badge stretch, the ray fell through, and its right part picked the sign-in sheet ("Only visitor allowed"). `BadgeTray` and `BadgeToken` swap places: left to right, badges, stand, sheet, stickers. Holding a badge, the player has the stand directly to the right. `BadgeToken` moves to local (-0.665, 0.602, 0), on the sage inlay (raised 0.002 to sit on it), world (-3.0975, 0.903, -0.95). `BadgeTray` moves to local (-0.265, 0.602, 0), world (-2.4975, 0.903, -0.95). Each keeps its own `FrontCollision` (badges 0.26 wide, stand 0.52), so the four stretches stay clean: -0.795 to -0.535, -0.525 to -0.005, 0.005 to 0.525, 0.535 to 0.795. **Left neighbour of the badge stretch:** the 0.23 m gap from the monitor panel's end (x -3.525) to the badge panel (x -3.2925) faces the station desk's right end, under the count module. Before taking, the badge panel wins there. When holding a badge, the nearest pieces within 0.5 m are the count module (about 0.34 m) and the stand (about 0.36 m). Using the count only reports it, and the stand is one step right. **Acceptable**, and much better than the sheet answering. The sticker supply at the run's right end already behaves: the sheet is on its only side.
2. **Left lamp off the coat.** `RegisterLamps/LampLeft` moves to local (-0.7, 0, 0), world (-5.55, 0, -1.7): x -5.835 to -5.265, clear of the coat stand's coat and short of x -5.4 at its centre, so it does not cover the registration screen (x -5.07 to -3.33). The critic suggested z -1.6, but there the lamp's box (z to -1.315) would overlap the station desk (from z -1.37) and fail the props test, so z stays -1.7. To take the lamp off the cloak mat's front edge, the mat gets shallower: `CloakMat` child scale (0.5, 1, **0.3**), so z -2.81 to -1.99, still under the coat stand's foot (z -2.7 to -2.1) and the brochure stand (z -2.625 to -2.175). Frame: the left lamp is now 1.05 m left of the station's centre line and the right one 1.35 m to the right. That is close enough to read as a pair, and the critic accepted it. `LampRight` stays at (-3.15, 0, -1.7).
3. **Welcome mat on the grid.** `Welcome` origin snaps from (-4.755, 0, 0.55) to (-4.75, 0, 0.55): mat x -5.65 to -3.85, z 0.13 to 0.97.
4. **Director removed** by the user (2026-12-27). Pip reads the Director's note for C3 and asks the C4 Explain question (challenge guide). The showcase stays as the back-right zone without a character; history rows keep their record.

**Props test changes for fix round 2:** `POSITIONS` `"Props/Reception/BadgeTray"`: (-2.4975, 0.903, -0.95); `"Props/TokenSupply/BadgeToken"`: (-3.0975, 0.903, -0.95); `"Props/Welcome/WelcomeMat"`: (-4.75, 0, 0.55); remove `"Director"` and any `seated` check if present. No count changes.

### Fix round 3 (approved, built amendment)

**The user (2026-12-27):** "re arrange the coat stand and brochure stand area to more space available." The cloakroom sat squeezed between the left wall, the end of the living wall, the run's back and `LampLeft`; its mat had shrunk to clear the lamp, and the lamp shade brushed the brochure stand in the camera view.

**The change.** The cloakroom moves back into the open back-left floor, centred in it, between the back-wall planters (front edge z -4.05) and the registration lamps (back edge z -1.985). The mat grows and the two stands spread apart on one axis. With the coat gone from behind it, `LampLeft` returns to its symmetric spot, so the two lamps frame the station evenly again.

| Group (world origin) | Piece | Local | World | Turn | Collision |
| --- | --- | --- | --- | --- | --- |
| `Cloakroom` (**-4.6**, 0, **-3.1**), was (-5.75, 0, -2.4) | `CloakMat` (`rug.tscn`, border override kept) | (0, 0, 0), child scale (**0.55**, 1, **0.5**), was (0.5, 1, 0.3) | x -5.72 to -3.48, z -3.78 to -2.42 (2.24 × 1.36 m) | 0° | no |
| | `CoatStand` | (**-0.5**, 0, 0), was (-0.4, 0, 0) | (-5.35, 0, -3.1); foot x -5.65 to -5.05; box x -5.53 to -5.17, z -3.28 to -2.92 | 0° | yes |
| | `BrochureStand` | (**0.43**, 0, 0), was (0.4, 0, 0); 0.5 in the first draft, moved in so `LampRight`'s shade clears it in the camera view | (-3.955, 0, -3.1); x -4.237 to -3.673; box x -4.255 to -3.655, z -3.325 to -2.875; 0.915 m from the coat stand's box | 0°, faces +Z | yes |
| `RegisterLamps` (-4.5, 0, -1.7) | `LampLeft` | (**-0.9**, 0, 0), was (-0.7, 0, 0) | (-5.85, 0, -1.7); x -6.135 to -5.565, z -1.985 to -1.415 | 0° | yes |
| | `LampRight` | (0.9, 0, 0), unchanged | (-3.15, 0, -1.7) | 0° | yes |

**Clearances (fix round 3)**

| Pair | Gap | Rule |
| --- | --- | --- |
| Coat stand foot to brochure stand | 0.92 m (boxes 1.02 m) | was 0.62 m |
| Mat to the back-wall planters (front edge z -4.05) | 0.27 m | - |
| Mat to the lamps (back edge z -1.985) | 0.435 m; neither lamp stands on the mat now | - |
| Mat to the living wall (x -6.62) and the bush planter (x -2.41) | 0.90 m and 1.07 m | free strips either side |
| Stands to the registration run (z -1.37) | 1.55 m (brochure stand) and 1.64 m (coat stand) | 0.4 m between groups |
| Stands to the lamps | 0.55 m (brochure stand to `LampRight`), 0.94 m (coat stand to `LampLeft`) | - |
| `LampLeft` to the registration screen (x from -5.07) | 0.495 m in x; its centre (x -5.85) stays well left of the critic's limit of -5.4 | does not cover the board |
| `LampLeft` to the station desk (z from -1.37) | 0.045 m | as `LampRight` |
| Every box | inside the usable area; nothing behind z -3.78 (limit -4.95); no overlaps | props test |

**Sight lines and readability.**
- The camera's line to the department banner's bottom (y 2.30) passes 4.6 m above z -3.1, and to the clock even higher. The stands are 1.88 m and 1.47 m tall, so the back-wall decor stays clear.
- The registration screen's shadow from the camera (top y 1.82) ends at z -2.53, so the stands and almost all of the mat show above the station.
- `LampLeft`'s shade (y 1.4-2.1 at z -1.7) can only cover heights 0 to 0.49 m at z -3.1, and only where it overlaps the coat stand's foot (0.085 m in x). The coat stays visible.
- `LampRight` and the brochure stand no longer overlap in x.

**Routes.**
- The cloakroom is a side area reached across the open back floor from the back centre. It stays off the lift landing, the 1.5 m routes and the counter's front.
- The strip behind the run (z -1.37 to -2.42) stays open apart from the lamps.

**Props test.**
- `POSITIONS`: no change. The cloakroom and lamp pieces are not listed, and the registration entries stay.
- The bounds and overlap checks cover the moved boxes.
- Optional: add `"Props/Cloakroom/CoatStand": Vector3(-5.35, 0, -3.1)` and `"Props/Cloakroom/BrochureStand": Vector3(-3.85, 0, -3.1)` to pin the new layout.
- No count changes.

No count changes. `ALLOWED_OVERLAPS` stays as it is. `test_room_concept_actions.gd` uses node paths and needs no change. Docs to update with the build: the floor 1 `Props` table in `floor-asset-guide.md` (`Register` and `Reception` positions; "a second `registration_desk` ... turned -90° ... an L" becomes "in a straight run").


## Story

**Opening Day at ByteWorks: guests step out of the lift onto a "WELCOME" mat, sign themselves in at the lamp-lit registration counter, hang up their coats, take a badge and a sticker, then wait with a coffee in cushioned armchairs beside a model of the ByteWorks tower.**

**Accent:** sage green #789278 (the theme's `theme_trim`), in three areas across the view: left (the registration desks' sage ends and the two lamp shades that frame them, the cloakroom mat), back centre (the refreshment station's band) and right (the lounge rug, its two lamp shades and the side-table top).

| Who, in order | What they do | What the room gives them |
| --- | --- | --- |
| 1. The player | steps out of the right lift door, finds the register blank, sets the guest count to zero (C1) | the "WELCOME" mat underfoot, and the station 2.5 m inside the lift, framed by two lamps: the first thing they meet |
| 2. Pip, hosting the guest area | sends the player to the screen, asks for badges and the visitor sticker, reads the Director's note about the chairs (C3), asks the C4 Explain question, and checks each RUN | Pip at (0.72, 0, 3.4) beside the RUN console, between two plant tables, clear of the 1.5 m routes |
| 3. The Director (not on the floor since revision 14) | asked for the chairs in a note (C3) | nothing: the user removed the character; the back right is the showcase |
| 4. The first visitor, from the lift | signs in, gets a badge and a sticker, sits down (C4) | one counter does all of it, then 1.5 m routes lead to the lounge |
| 5. Waiting guests (implied, not characters) | hang up a coat, take a leaflet, pour a coffee, wait | the cloakroom behind registration, the refreshment nook under the lesson board, the lounge |

**Why registration stands at the lift (amendment: one straight run, station at (-4.5, 0, -0.95)):** guests sign themselves in before they meet anyone, so registration is the first thing inside the lift. The screen faces the camera and the hand-out counter continues it in one straight run, so every piece faces the player from the front, and the count stays in view wherever the player works. Every other position tried breaks a route or the lounge (see Decisions).

## Challenge walkthrough

The badge stand and the sign-in sheet start empty, and the two supplies sit on the hand-out counter, so no challenge looks solved before the player acts. Interior layout only; the puzzle code is not part of this spec.

| Challenge | Step | Object or spot | World position | Starting state |
| --- | --- | --- | --- | --- |
| all | pick up a token | `TokenSupply/BadgeToken` left of the badge stand, `TokenSupply/VisitorToken` right of the sign-in sheet. Each is an endless supply: taking one leaves it in place | (-3.0975, 0.90, -0.77) and (-1.1025, 0.90, -0.77), moved to the counter's front edge so they are within reach (amendment, fix round 2) | one endless badge supply, one endless sticker supply |
| C1 `guests = 0` | press Enter at the registration screen to confirm 0 (E adds a guest, Z undoes) | `Register/GuestCounter` (`tap_count`), the registration monitor headed "REGISTRATION" | (-4.2, 0.90, -0.95) | screen on, count blank ("--"); the confirmed value shows on the counter |
| C1-C4 | check the counter | `Register/NumericCounter`, the count module in the screen beside "COUNT"; the room's only number display | (-3.75, 1.28, -0.88) | "--", then 0 guests, 2 badges, 4 chairs, 1 visitor |
| C2 `badges = 2` | place two badges by the counter | `Reception/BadgeTray`, the badge stand; badges hang on its hooks | (-2.4975, 0.90, -0.95) | three empty hooks |
| C3 `chairs = 4` | press E at a chair to set one out, four times, then press Enter to confirm `chairs = 4` | `Seating/VisitorChair1`-`8` (`guest_armchair`, spares `2`-`8`): each press sets the next chair out | spots in Layout | **1 chair shows** (`VisitorChair1`); `2`-`8` hidden |
| C4 `visitors = 1` | place one visitor sticker | `Reception/VisitorTray`, the sign-in sheet with three dashed circles | (-1.7025, 0.90, -0.95) | three empty circles |

The screen faces +Z, tilted back 30°. In play the camera follows the player at 11.5 m, held inside the room; **C** gives a 21.4 m overview. The count is unobstructed from every work spot; only the open task panel covers it while the player is at the chairs.

## Sources

| Guide | What it asks for |
| --- | --- |
| `floor-asset-guide.md`, floor 1 row | ENV-01 (shell modules), FUR-01 (desk and counter), FUR-02 (chairs), PRP-01 (tokens), UI-01 (board), UI-02 (counter display). Material variant: warm desk and chair finishes. One registration station (`registration_desk`, `registration_monitor`, `registration_counter`) holds the register screen with the count built in; a second `registration_desk` hands out badges and stickers with a `badge_stand` and a `visitor_sheet`. OBS-02 trolley across the left lift door. The row also lists ENV-02 (door), which floor 1 does not use: the room has no doorway |
| `floor-challenge-guide.md`, Floor 1 | Objective: open the visitor register and welcome the first guests. Props: registration screen with a counter, badges, visitor stickers, guest chairs. Obstacle: a delivery trolley blocks the left lift door; the player enters through the right door |
| C1 Guided `guests = 0` | use the registration screen; the count goes from blank to 0 |
| C2 Act `badges = 2` | place two badge tokens by the counter |
| C3 Act `chairs = 4` | set out four visitor chairs; Pip reads a note from the Director ("Guests shouldn't have to stand. Four chairs, please.") |
| C4 Explain `visitors = 1` | place one visitor token; Pip asks what was stored and where |
| "Lore: ByteWorks badges" | every person wears a badge; visitors are handed one on Floor 1 when they sign in. Nothing on floor 1 looks like a badge reader or gate (floors 9-13) |
| User rules (revisions 13-14) | no receptionist and no staff seat; no sofa, bench or any extra seating (the player sets out the visitors' seats); the cubicle goes, and so does the Director (removed by the user, 2026-12-27) |
| How C3 counts | the code (`_classify_prop` in `room_concept_actions.gd`) counts a prop as a chair if its object id contains "visitor_chair" or its scene is `visitor_chair.tscn`. The id comes from the node name (`room_object_finder.gd`, `_build_unique_object_id`: `VisitorChair1` gives `visitor_chair_1`). So the `VisitorChairN` nodes are counted, and they instance `guest_armchair.tscn`. No other piece may be named like them or look like a chair |
| `interior-style-guide.md` | rules R1-R10, decor kit, score 4 or more on every rule |

## Room measurements

From `tools/world/measure_room.gd -- 1` and `measure_objects.gd`. Metres; +Y up, -Z the back wall, +Z toward the preview camera.

| Feature | Where |
| --- | --- |
| Floor | x -7.15 to 7.15, z -5.25 to 4.45; tiles at y 0.008 |
| Usable area | x -6.7 to 6.7, z -4.95 to 4.45 (the props test fails any collision box outside it; the check is strict, with no tolerance) |
| Front edge | open toward the camera: only `WallsLounge_FrontBase` (y up to 0.06) at z 4.45 |
| Main entrance | elevator in the left wall, opening z 0.1 to 1.7 at x -6.8, two leaves (right z 0.10-0.89, left 0.90-1.69); call plate at z 1.95-2.15 |
| Left wall | windows, not doors: rear gap z -1.3 to -0.5 (base to y 1.10), front gap z 2.8 to 3.6 (base to y 1.10). Pilaster foot x -7.02 to -6.72, z -1.85 to -1.35. Living wall x -6.87 to -6.62, z -5.02 to -2.80, y 0.32 to 3.13 |
| Right wall | glass z -3.85 to 3.45 on a 1.0 m base; solid ends z -5.2 to -3.85 and 3.45 to 4.25 |
| Back wall | wainscot face z -5.05; high windows (glass y 5.70-7.00) at x -6.2 to -5.0, -4.6 to -3.4, 3.4 to 4.6, 5.0 to 6.2; pilasters x ±6.75, ±3.1 |
| Back-wall decor | lesson board x -2.15 to 2.15, y 1.73 to 4.28; company sign y 4.72-5.28; department banner x -6.2 to -3.8, y 2.30-2.80; clock x -5.36 to -4.64, y 2.94-3.66; chapter emblem x 4.20 to 5.64, y 2.28-3.72 |
| Planters (with leaf spread) | back left: fern x -6.84 to -5.95, bowl -5.23 to -4.36, bush -3.56 to -2.41 (all z -4.94 to -4.05). Back right: snake x 2.67 to 3.21 (z -4.94 to -4.43), bush 5.04 to 5.95, fig 5.66 to 6.69. Right wall, all x 5.65 to 6.72, from z -4.06 to 4.03. Left: snake x -6.78 to -6.42, z -0.48 to -0.12; trail and palm x -6.84 to -5.18, z 2.50 to 4.19 |
| Preview camera | (0, 18.99, 9.9), pitched 60° down, fov 40°. A sight line to a back-wall point at height h climbs 1.153 m per metre toward the camera, so a piece standing at depth z hides wall decor only if it is taller than h + 1.153 × (z + 5.07). About 60-66 px per metre at the overview; a vertical face is foreshortened to about half, a floor surface to about 0.87 |

### Object sizes

Floor 1 places every group at scale 1.5.

| Model | Native w × h × d | Placed | Notes |
| --- | --- | --- | --- |
| `registration_desk` | 1.60 × 0.60 × 0.56 | 2.40 × 0.90 × 0.84 | used twice; flat top y 0.60 |
| `registration_monitor` | 1.16 × 0.62 × 0.37 | 1.74 × 0.93 × 0.56 | screen tilted back 30°; top at y 1.82 in the room |
| `registration_counter` | 0.42 × 0.27 × 0.17 | 0.63 × 0.41 × 0.26 | count module |
| `badge_stand` / `visitor_sheet` | 0.48 × 0.205 × 0.29 / 0.48 × 0.122 × 0.29 | 0.72 × 0.31 × 0.44 / 0.72 × 0.18 × 0.43 | three drop spots each |
| `guest_armchair` | 0.48 × 0.79 × 0.50 | 0.72 × 1.18 × 0.75 | collision 0.48 × 0.79 × 0.50 at (0, 0.39, -0.02): back edge 0.405, front edge 0.345 from the origin |
| `rug` | 2.72 × 0.025 × 1.82 | 4.07 × 0.04 × 2.72 | no collision |
| `low_table` / `side_table` | 0.92 × 0.32 × 0.52 / 0.42 cube | 1.38 × 0.48 × 0.78 / 0.62 | tops at y 0.30 / 0.40 native |
| `floor_lamp` | 0.38 × 1.41 × 0.38 | 0.56 × 2.12 × 0.56 | sage shade y 1.0-1.4 native |
| `refreshment_station` | 1.20 × 0.95 × 0.40 | 1.80 × 1.43 × 0.60 | top anchor (0, 0.60, 0.05); top x 0.30 to 0.60 clear for napkins |
| `coat_stand` | 0.40 × 1.25 × 0.40 | 0.60 × 1.88 × 0.60 | collision 0.24 × 1.25 × 0.24 |
| `brochure_stand` | 0.38 × 0.98 × 0.29 | 0.56 × 1.47 × 0.43 | collision 0.40 × 1.00 × 0.30 |
| `storage_shelf` | 1.06 × 1.52 × 0.41 | 1.59 × 2.28 × 0.61 | shelf anchors y 0.117, 0.447, 0.777, 1.107 |
| `file_folder` / `paper_stack` / `storage_bin` | 0.35 × 0.27 × 0.05 / 0.23 × 0.05 × 0.19 / 0.31 × 0.23 × 0.33 | ×1.5 | no collision |
| `office_trolley` | 0.56 × 0.94 × 1.00 | 0.84 × 1.41 × 1.50 | |
| `welcome_mat` (**new**) | 1.20 × 0.015 × 0.55 | 1.80 × 0.02 × 0.83 | see Missing |
| `tower_model` (**new**) | 0.60 × 1.30 × 0.60 | 0.90 × 1.95 × 0.90 | see Missing |
| `table_plant` (**new**) | 0.30 × 0.40 × 0.30 | 0.45 × 0.60 × 0.45 | see Missing |

## Top-down plan

**Updated for the amendment and fix rounds 1-3** (straight counter with badges left of the stand, lamps framing the station at x -5.85 and -3.15, the cloakroom centred in the back-left floor on a larger mat, plant tables centred on RUN at x -0.5, welcome mat at x -4.75, no Director). One character is 0.25 m; x from -7.15 (left) to 7.15, each row's z (its back edge) on the right. Back wall at the top, camera at the bottom. Dotted boxes are zones 1-4. Drawn from the Layout footprints.

```text
####################FFFFFFFFFFFFFFFFF####################  z -5.25
#vppp         ppppp     .KKKKKKK....   pp.SSSSSS.pppppp #  z -5.00
#vppp   ppp   ppppp     .KKKKKkK nn.   pp SSSSSS pppppp #  z -4.75
#vppp   ppp   ppppp     .KKKKKKK nn.   .  SSSSSS pppppp #  z -4.50
#vppp   ppp   ppppp     ............   .          .pppp #  z -4.25
#v.......................              .          .pppp #  z -4.00
#v.   _________         .              .          .pppp g  z -3.75
#v.   cc_______         .              .          .     g  z -3.50
#v.   cc____hh_         .              .          .     g  z -3.25
#v.   cc_______         .              .   YYYY   .     g  z -3.00
# .   _________         .              .   YYYY   .pppp g  z -2.75
# .                     .              .   YYYY   .pppp g  z -2.50
# .                     .              ............pppp g  z -2.25
# . **         **       .                          pppp g  z -2.00
# . **         **       .                               g  z -1.75
# .                     .                               g  z -1.50
w .   rrMMMMCCCDDbbbuuuDD     ..................   pppp g  z -1.25
w .   rrMMMMCCCDabbbuuuDi     .***777~tt~888***.   pppp g  z -1.00
w .   rrMMMMCCCDDDDDDDDDD     .***777~tt~888***.   pppp g  z -0.75
#pp                     .     .111777~tt~888333.   pppp g  z -0.50
#pp                     .     .111~~~~~~~~~~333.   pppp g  z -0.25
E .                     .     .111~~~~~~~~~~333.   pppp g  z +0.00
E .   WWWWWWW           .     .~~~~~LLLLLL~~~~~.        g  z +0.25
E .o  WWWWWWW           .     .222~~LmmLmL~~444.        g  z +0.50
E .   WWWWWWW           .     .222~~LLLLLL~~444.        g  z +0.75
E TTTTTT                .     .222~~~~~~~~~~444.        g  z +1.00
E TTTTTT                .     .~~~~~~~~~~~~~~~~.   pppp g  z +1.25
E TTTTTT                .     .555~~~~~~~~~~666.   pppp g  z +1.50
# .   xxx               .     .555~~~~~~~~~~666.   pppp g  z +1.75
# .   xxx               .     .~~~~~~~~~~~~~~~~.   pppp g  z +2.00
# ....xxx................     ..................   pppp g  z +2.25
#ppppppp     fff         RRR         fff           pppp g  z +2.50
wppppppp     fff         RRR         fff           pppp g  z +2.75
wppppppp     fff         RRR         fff           pppp g  z +3.00
wppppppp                       P                   pppp g  z +3.25
#ppppppp                                           pppp #  z +3.50
#ppppppp                                           pppp #  z +3.75
#ppppppp                                                #  z +4.00
=========================================================  z +4.25
```

| Mark | Meaning |
| --- | --- |
| `#` `=` | wall; open front edge toward the camera |
| `E` | elevator opening (main entrance), z 0.1 to 1.7 |
| `w` `g` | windows in the left wall; glass wall on the right |
| `F` | lesson board on the back wall |
| `p` `v` | shell planters; living wall |
| `.` | zone outline: 1 arrival and registration (left), 2 lounge, 3 refreshment nook, 4 showcase |
| (blank) | clear floor: routes, turning circles, queueing and briefing space |
| `W` `o` | "WELCOME" entrance mat, new; the player's start on it |
| `T` `x` | delivery trolley (OBS-02) across the left lift door; delivery box and note |
| `r` `M` `C` | registration station: sage end, screen (C1, UI-01), count (UI-02) |
| `D` `b` `a` `u` `i` | hand-out counter, now in line with the station; on it, left to right: badge supply, badge stand (C2), sign-in sheet (C4), sticker supply |
| `*` | floor lamps: two framing registration (new), two at the lounge's back corners |
| `_` `c` `h` | cloakroom mat (new); coat stand; brochure stand, both moved onto the mat's axis |
| `~` `1`-`8` | lounge rug; chair spots `VisitorChair1`-`8` (guest armchairs; only `1` shows at the start) |
| `t` `L` `m` | side table with leaflets; low table; magazine stacks |
| `K` `k` `n` | refreshment station; napkins; recycling bin |
| `S` `Y` | showcase: bookcase (new), ByteWorks tower model (new) |
| `f` | plant tables (side table with a potted plant), new |
| `R` `P` | RUN console; Pip |

The wheelchair space is the open rug between spots 5 and 6, a 1.5 m circle at (2.6, 0, 1.8).

## Zones

| Zone | Job | Anchor | Contents | Footprint |
| --- | --- | --- | --- | --- |
| 1 Arrival and registration | step out onto the welcome mat, sign in, hang up a coat; C1, C2, C4 and the live count; holds the obstacle | the registration run (station and hand-out counter in one line), framed by two lamps | welcome mat, trolley, delivery box and note; registration screen with count, hand-out counter, badge stand and supply, sign-in sheet and supply; behind the run, the cloakroom on its mat (coat stand, brochure stand) | x -6.6 to -1.0, z -3.95 to 2.45 |
| 2 Waiting lounge | C3: the chairs; where signed-in guests wait | the sage rug | 8 chair spots (1 shown at start), low table with two magazine stacks, side table with leaflets, two floor lamps, wheelchair space at the front | x 0.4 to 4.8, z -1.3 to 2.4 |
| 3 Refreshment nook | self-serve coffee and tea; something at the lesson board's base | the refreshment station under the board | station, napkins, recycling bin | x -1.2 to 1.8, z -4.95 to -3.9 |
| 4 Showcase (replaces the Director's corner) | shows guests the company they are visiting | the ByteWorks tower model, with the bookcase under the back window | tower model, bookcase with two report binders and leaflets | x 2.6 to 5.5, z -4.95 to -1.9 |

**Front row, not a zone:** the RUN console with Pip, framed by a plant table on each side at the same depth (z 2.9). It is where the player runs the code, and the tables give the front of the room some weight without blocking it.

**Open floor:** in front of the registration run and the lift (arriving, queueing, turning); between the counter and the lounge and past RUN (the 1.5 m routes); the back centre in front of the refreshments (briefing space, the walk to the coffee); the front edge beyond z 3.3 except the two low plant tables.

## Layout

Every group is scaled 1.5 (`Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, x, y, z)`). Group origins are world positions; child positions and turns are local (multiply positions by 1.5 for world offsets). Turns are about +Y, counter-clockwise from above: 90° turns +Z toward +X. **Status** says what revision 14 does: **keep**, **move**, **new** or **remove**.

| Group (world origin) | Piece | Scene or model | Asset ID | Purpose | Local position | World centre and extent | Turn | Faces | Collision | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Register` (-4.5, 0, -0.95) **amended** | `RegistrationDesk` | `registration_desk.tscn` | FUR-01 variant | carries the station; sage end is an accent | (0, 0, 0) | x -5.7 to -3.3, z -1.37 to -0.53 | 0° | +Z | yes | **move** (amendment) |
| | `GuestCounter` | `registration_monitor.tscn`, prompt "Registration"; no direct child named `Text` | UI-01 | C1 screen | (0.2, 0.6, 0) | (-4.2, 0.90, -0.95) | 0° | +Z, tilted back 30° | front panel only | moves with the group |
| | `NumericCounter` | `registration_counter.tscn`, `Text` "--" | UI-02 | the live count | (0.5, 0.856, 0.044) | (-3.75, 1.28, -0.88) | 0° | +Z, tilted | no | moves with the group |
| `Reception` (-2.1, 0, -0.95) **amended** | `OfficeDesk` | `registration_desk.tscn` | FUR-01 variant | hand-out counter, 0.90 m high, in line with the station | (0, 0, 0) | x -3.3 to -0.9, z -1.37 to -0.53 | **0°** | +Z | yes | **move and turn** (amendment) |
| | `BadgeTray` | `badge_stand.tscn`, prompt "Badge Stand", floor-owned `Body` (`FrontCollision`) | drop spot | C2 | (-0.265, 0.602, 0) | (-2.4975, 0.903, -0.95) | 0° | +Z | front panel | **move** (amendment, fix round 2) |
| | `VisitorTray` | `visitor_sheet.tscn`, prompt "Sign-in Sheet", floor-owned `Body` (two panels) | drop spot | C4 | (0.265, 0.60, 0) | (-1.7025, 0.90, -0.95) | 0° | +Z | front panel (amendment) | **move** |
| `TokenSupply` (-2.1, 0, -0.95) **amended** | `BadgeToken` | `badge_token.tscn`, `endless_supply`, count plate, `Body` (`FrontCollision`) | PRP-01 | endless badges (C2 uses two) | (-0.665, 0.602, 0) | (-3.0975, 0.903, -0.95) | 0° | up | front panel | **move** (amendment, fix round 2) |
| | `VisitorToken` | `visitor_token.tscn`, `endless_supply`, count plate, `Body` | PRP-01 | endless stickers (C4 uses one) | (0.665, 0.60, 0) | (-1.1025, 0.90, -0.95) | 0° | up | front and end panels (amendment) | **move** |
| `RegisterLamps` (-4.5, 0, -1.7) **amended** | `LampLeft`, `LampRight` | `floor_lamp.tscn` | decor | frame the station symmetrically about x -4.5 (R2); sage shades repeat the accent | (-0.9, 0, 0), (0.9, 0, 0) | (-5.85, 0, -1.7) and (-3.15, 0, -1.7); x -6.135 to -5.565 and -3.435 to -2.865, z -1.985 to -1.415 | 0° | - | yes | **new**; left lamp moved in fix round 2, restored in fix round 3 |
| `Welcome` (-4.75, 0, 0.55) **fix rounds 1-2** | `WelcomeMat` | `welcome_mat.tscn` | decor | the room's welcome, flat at the lift landing, just right of the player's start so the word is never under the player; its left edge lines up with the delivery box's (x -5.66) | (0, 0, 0) | x -5.65 to -3.85, z 0.13 to 0.97; clear of the trolley (z 0.98) and the run's front (z -0.53) | 0° | lettering up, reading from the camera | no | **new**; group **moves** from (-5.1, 0, -0.95), then off the spawn from (-5.7, 0, 0.55) |
| | `WelcomeSign` | `welcome_sign.tscn` | decor | the A-frame, unreadable at the overview (R10) | - | - | - | - | - | **remove** |
| `Cloakroom` (-4.6, 0, -3.1) **fix round 3** | `CloakMat` | `rug.tscn`, child scale (0.55, 1, 0.5), border override as the lounge rug | decor | anchors the cloakroom (R1, R6) | (0, 0, 0) | x -5.72 to -3.48, z -3.78 to -2.42 | 0° | - | no | **new**; moved and enlarged in fix round 3 |
| | `CoatStand` | `coat_stand.tscn` | decor | coats, after signing in | (-0.5, 0, 0) | (-5.35, 0, -3.1); foot x -5.65 to -5.05; box x -5.53 to -5.17 | 0° | - | yes | **move** (fix round 3) |
| | `BrochureStand` | `brochure_stand.tscn` | decor | visitor leaflets | (0.5, 0, 0) | (-3.85, 0, -3.1); x -4.13 to -3.57, box z -3.325 to -2.875 | 0° | +Z | yes | **move** (fix round 3) |
| `Seating` (2.6, 0, 0.4) | `Rug` | `rug.tscn`, scale z 1.18; **border material override**: `paper_warm` surface to `kraft_body` #b98a52 | decor | lounge anchor | (0, 0, 0.15) | x 0.58 to 4.62, z -0.97 to 2.22 | 0° | - | no | keep, **recolour** |
| | `VisitorChair1`, `2`, `5` | `guest_armchair.tscn`; `2` and `5` hidden, `spare_prop` | FUR-02 | C3 | (-1.05, 0, -0.3), (-1.05, 0, 0.3), (-1.05, 0, 0.9) | x 1.03; z -0.05, 0.85, 1.75 | 90° | +X | yes | keep |
| | `VisitorChair3`, `4`, `6` | `guest_armchair.tscn`, hidden, `spare_prop` | FUR-02 | C3 | (1.05, 0, -0.3), (1.05, 0, 0.3), (1.05, 0, 0.9) | x 4.18; z -0.05, 0.85, 1.75 | -90° | -X | yes | keep |
| | `VisitorChair7`, `8` | `guest_armchair.tscn`, hidden, `spare_prop` | FUR-02 | C3 | (-0.54, 0, -0.67), (0.54, 0, -0.67) | x 1.79, 3.41; z -0.605 | 0° | +Z | yes | keep |
| | `SideTable`, `LeafletStack1` | `side_table.tscn`, `paper_stack.tscn` | decor | shared table at the back of the group | (0, 0, -0.65), (0, 0.4, -0.65) | (2.6, 0, -0.575) | 0° | - | table yes | keep |
| | `FloorLamp`, `FloorLamp2` | `floor_lamp.tscn` | decor | the lounge's back corners | (1.1, 0, -0.8), (-1.1, 0, -0.8) | (4.25, 0, -0.8), (0.95, 0, -0.8) | 0° | - | yes | keep |
| | `LowTable`, `MagazineStack1`, `MagazineStack2` | `low_table.tscn`, `paper_stack.tscn` ×2 | decor | centre table with magazines | (0, 0, 0.15), (∓0.2, 0.3, 0.15) | (2.6, 0, 0.625); x 1.91 to 3.29, z 0.235 to 1.015 | 0°; stack 2 at 90° | - | table yes | keep |
| `Refreshments` (0, 0, -4.6) | `RefreshmentStation` | `refreshment_station.tscn` | decor | self-serve coffee under the board | (0, 0, 0) | x -0.9 to 0.9, z -4.9 to -4.3 | 0° | +Z | yes | keep |
| | `NapkinStack` | `paper_stack.tscn` | decor | napkins on the clear end (x 0.30 to 0.60 native) | (0.42, 0.6, 0.05) | (0.63, 0.90, -4.525) | 0° | - | no | keep |
| | `RecyclingBin` | `storage_bin.tscn` | decor | cup bin | (0.85, 0, 0) | (1.275, 0, -4.6) | 0° | +Z | no | keep |
| `Showcase` (4.05, 0, -4.6) | `Bookcase` | `storage_shelf.tscn` | decor | company bookcase under back window 02, against the wall | (0, 0, 0) | x 3.255 to 4.845, z -4.91 to -4.29; 2.28 m tall | 0° | +Z | yes | **new** |
| | `ReportBinder1`, `ReportBinder2` | `file_folder.tscn` | decor | annual reports, spines out on the third shelf | (-0.3, 0.777, 0), (-0.25, 0.777, 0) | (3.60, 1.17, -4.6), (3.675, 1.17, -4.6) | 90° | spine +Z | no | **new** |
| | `ShelfLeaflets` | `paper_stack.tscn` | decor | leaflets on the second shelf | (0.2, 0.447, 0) | (4.35, 0.67, -4.6) | 0° | - | no | **new** |
| | `TowerModel` | `tower_model.tscn` (**missing**) | decor | a scale model of the ByteWorks tower on a plinth: the building the player is about to climb | (0, 0, 1.3) | (4.05, 0, -2.65); x 3.6 to 4.5, z -3.1 to -2.2; 1.95 m tall | 0° | plaque on +Z | yes | **new** |
| `FrontPlants` (-0.5, 0, 2.9) **fix round** | `SideTableLeft`, `SideTableRight` | `side_table.tscn` | decor | a low piece each side of the RUN console, centred on its axis x -0.5 (R3, R6 front) | (-2, 0, 0), (2, 0, 0) | (-3.5, 0, 2.9) and (2.5, 0, 2.9); x -3.81 to -3.19 and 2.19 to 2.81, z 2.59 to 3.21. 2.35 m from RUN each side; 1.13 m from the delivery box; 0.37 m from the rug | 0° | - | yes | **new** |
| | `PlantLeft`, `PlantRight` | `table_plant.tscn` | decor | small potted plants on the tables | (-2, 0.4, 0), (2, 0.4, 0) | (-3.5, 0.60, 2.9) and (2.5, 0.60, 2.9) | 0° | - | no | **new** |
| `Obstacle` (-5.9, 0, 1.40) | `OfficeTrolley`, `DeliveryBox`, `DeliveryNote` | `office_trolley.tscn`, `cardboard_box.tscn`, `paper_stack.tscn` | OBS-02, decor | trolley across the left lift door; the rest of the delivery | (0, 0, 0) turned 90°; (0.4, 0, 0.5); (0.4, 0.35, 0.5) | trolley x -6.68 to -5.18, z 0.98 to 1.82; box (-5.3, 0, 2.15) | 90°; 0° | handle -X | yes | keep |
| `DirectorCubicle` (4.1, 0, -2.75) | `Desk`, `Chair`, `PartitionBack`, `PartitionSide`, `FileFolder`, `Laptop` | `office_desk`, `office_chair`, `cubicle_partition` ×2, `file_folder`, `laptop` | FUR-01, FUR-02 | the user: a guest area has no cubicle | - | - | - | - | - | **remove** the group |
| floor root | `Director` | `director.tscn` | NPC | removed by the user (2026-12-27) | - | - | - | - | - | **remove** |
| floor root | `Pip`, `OperationsManager` | as before | - | host; player | - | (0.72, 0, 3.4); (-6.2, 0, 0.5) | 0° | +Z | as before | keep |
| `RoomShellLounge` | `RunConsole` | the shell's | - | RUN button, moved by the floor | - | (-0.5, 0, 2.9); x -0.84 to -0.16, z 2.58 to 3.22 | 0° | +Z | yes | keep |

`interactive_objects` does not change: the screen, count, both holders, both supplies and `VisitorChair1`-`8`.

Counted props: 8 `VisitorChair` nodes (`guest_armchair`), only `VisitorChair1` shown at the start; one endless `BadgeToken`, one endless `VisitorToken`; both holders empty. No other piece is a chair, stool, bench, sofa, footstool, badge, sticker, reader or screen. The removed office chair was the only other seat in the room, so the guest armchairs are now the only chairs on the floor.

### Changes from revision 13

| Change | Piece | From | To |
| --- | --- | --- | --- |
| removed | `Props/DirectorCubicle` (desk, chair, two partitions, folder, laptop) | (4.1, 0, -2.75) | - |
| removed | `Welcome/WelcomeSign` | (-5.1, 0, -0.95) | - |
| moved, then removed | `Director` | (4.1, 0.12, -3.45), seated, typing | revision 14 planned (3.0, 0, -2.65), standing; the user then removed the character from the floor (2026-12-27) |
| moved | `Welcome` group origin | (-5.1, 0, -0.95) | (-5.7, 0, 0.55) |
| moved | `Cloakroom` group origin (children keep their world x: coat stand -6.35, brochure stand -5.15) | (-5.9, 0, -2.4), children at local -0.3 and 0.5 | (-5.75, 0, -2.4), children at local -0.4 and 0.4 |
| added | `Welcome/WelcomeMat` | - | (-5.7, 0, 0.55) |
| added | `Cloakroom/CloakMat` | - | (-5.75, 0, -2.4), child scale (0.5, 1, 0.4) |
| added | `RegisterLamps/LampLeft`, `LampRight` | - | (-4.5, 0, -1.7), (-1.8, 0, -1.7) |
| added | `Showcase/Bookcase`, `ReportBinder1`-`2`, `ShelfLeaflets`, `TowerModel` | - | bookcase (4.05, 0, -4.6); tower (4.05, 0, -2.65) |
| added | `FrontPlants/SideTableLeft`, `SideTableRight`, `PlantLeft`, `PlantRight` | - | (-3.0, 0, 2.9), (3.0, 0, 2.9) |
| recoloured | `Seating/Rug` (and the new `CloakMat`): the cream `paper_warm` border becomes `kraft_body` | - | material override on the instance |
| unchanged | `Register`, `Reception`, `TokenSupply`, every `VisitorChair`, `Refreshments`, `Obstacle`, RUN, Pip, the player | - | - |

### How things are selected (revisions 10-14; the amendment above replaces the panel layout)

The game picks the interactive object whose collision the player faces, then the nearest within 0.5 m of its visible bounds. The screen owns a thin front panel 1.45 wide across the station's front. Each holder and supply owns a floor-scene `StaticBody3D` named `Body` with thin boxes 0.02 × 0.5 × 0.20-0.30 at local (±0.285, -0.32, 0), just outside the counter's long sides; the badge stand and badge supply have only the east one, because the station desk fills their west side. C2 is done from the east side of the counter. Placed tokens follow `DropSpot1`-`3` in the holder's scene: badge stand (-0.15 / 0 / 0.15, 0.1085, 0.0505), tilt 45°; sign-in sheet (-0.151 / 0 / 0.151, 0.047, 0.0582), tilt 17°; then they stack three deep, and after nine only the number goes up.

With the amendment, `LampRight` stands behind the joint of the two desks (x -3.15) and nothing stands behind the counter that the player needs: every piece is picked from the front.

### Clearances (revision 14)

| Pair | Gap | Rule |
| --- | --- | --- |
| `LampLeft` / `LampRight` to the desks (z -1.37) | 0.045 m | part of the registration group (amendment positions) |
| `LampLeft` (x -6.135 to -5.565) to the registration screen (x from -5.07) and the cloak mat (z to -2.42) | 0.495 m; 0.435 m | does not cover the board; off the mat (fix round 3) |
| `WelcomeMat` to the trolley (z 0.98) and the station's left end (x -4.35) | 0.015 m and 0.45 m | flat, no collision |
| `CoatStand` to the living wall (x -6.62) and the back-wall planters (z -4.05) | 1.09 m (box 1.27 m); 0.77 m (box) | free-standing, 0.3 m or more from walls (fix round 3) |
| `CoatStand` to `BrochureStand` | 0.92 m (feet), 1.02 m (boxes) | one group, symmetric on the mat (fix round 3) |
| `BrochureStand` to the registration desk (z -1.37) | 1.55 m | (fix round 3) |
| `Bookcase` box to the usable edge (z -4.95), snake planter (x 3.21), bush planter (x 5.04) | 0.04, 0.045, 0.195 m | against the wall |
| `TowerModel` to the bookcase, lounge lamp (z -1.085), chair spot 8 (z -1.01) | 1.19, 1.115, 1.19 m | 0.4 m between groups |
| `TowerModel` to the recycling bin (x 1.51) | 2.09 m | open back floor between the nook and the showcase |
| Plant tables to RUN (x -0.84), to Pip (x 0.72), and to the lounge rug edge (z 2.22) | 1.85 m, 1.97 m, 0.37 m | 1.5 m routes kept |
| Route between the run's front (z -0.53) and RUN (z 2.58); run's right end (x -0.9) to chair spot 1 (x 0.62) | 3.1 m; 1.52 m | 1.5 m route (amendment) |
| Every new collision box | inside x -6.7 to 6.7, z -4.95 to 4.45; overlaps no other box | props test |

### Routes and sight lines (expected; re-measure after the build)

| Check | Expected result |
| --- | --- |
| Lift opening | 0.82 m through the right door, unchanged |
| Main routes | unchanged: the new pieces stand behind the station, in the freed back right, against walls, or on the front row outside the 1.5 m routes |
| Count in view | from the lift, station, counter, RUN and every chair: the lamps stand behind the station, so nothing new is between the camera and the count |
| Back-wall decor | the bookcase (2.28 m, front edge z -4.29) stays under the camera's line to the emblem's bottom (2.42 at its back edge, 3.12 at its front); the tower model's top (1.95 at z -2.2) is 4.8 m under that line. The coat stand and brochure stand are 5.4 m under the line to the banner. The board, banner, clock and emblem stay in full view |
| What the tower hides | from the camera, the narrow tower body covers the bookcase's lowest 0.58 m in the middle; the binders (y 1.17) and leaflets stay visible |
| Use of the floor | about 53% clear (57% before revision 13), still well over a third |

## Finishes

| Piece | Finish |
| --- | --- |
| Existing props | their own materials (`wood_warm`, `wood_ink_trim`, `kraft_body`, brass, `cloth_terracotta` cushions on the armchairs); no overrides except the rug border |
| Rug border (lounge rug and cloak mat) | the `paper_warm` #f4ecd8 border surface overridden with `kraft_body` #b98a52 on these two instances only, so the brightest edge in the room no longer pulls the eye from registration. The sage field stays |
| New models | inside the art direction's set: `wood_warm`, `wood_ink_trim`, `kraft_body`, `paper_warm`, `brass`, `cloth_sage` (see Missing). No new accent: no red; teal only as information (brochure bands); yellow only on the delivery box's tape |

## Style check

The room-critic scored the revision 13 build at 3 on R2, R3, R6 and R10. Expected after revision 14:

| Rule | How the design meets it | r13 | Expected |
| --- | --- | --- | --- |
| R1 Zones | four zones, each with one anchor: the framed L, the rug, the refreshment station, the tower model; the cloakroom now sits on its own mat inside zone 1 | 4 | 5 |
| R2 Focal point | two matched lamps frame the station about its desk's centre line, the rug's cream border is toned to kraft, and the A-frame no longer competes beside it. Still left of the room's centre line, because it stays at the lift | 3 | 4 |
| R3 Alignment | the coat stand and brochure stand share one axis (z -2.4) and sit symmetrically on their mat; the plant tables share RUN's axis (z 2.9) and mirror about x 0; the tower and bookcase share x 4.05; all turns 0° or 90° on the 0.05 m grid. `Reception` stays off-grid so the desks meet | 3 | 4 |
| R4 Groupings | every piece belongs to a group: lamps with the station, mat with the cloakroom, bookcase with the tower, tables with RUN | 4 | 5 |
| R5 Clearance | 1.5 m routes kept; the lift door 0.82 m by request; wall pieces 0.04-0.10 m off | 4 | 4 |
| R6 Balance | back right now holds the tower and bookcase in place of the cubicle; the back left holds the cloakroom on a mat; the front holds two low plant tables either side of RUN. Tall pieces alternate across the view: lamps, coat stand, refreshments, lamps, bookcase, tower | 3 | 4 |
| R7 Restraint | small decor per zone: zone 1 mat, box, note (3); lounge leaflets and two magazine stacks (3); nook napkins and bin (2); showcase two binders and leaflets (3); front two plants. No extra seating | 4 | 4 |
| R8 Palette | warm wood, kraft, cream and brass; sage in three areas; the kraft rug border calms the lounge | 4 | 4 |
| R9 Storytelling | one sentence from the render: a lobby opening for its first guests, with a welcome mat, a lamp-lit sign-in counter, a cloakroom, coffee, a lounge of armchairs, and a model of the tower | 4 | 5 |
| R10 Readability | "WELCOME" lies flat on the mat, about 1.6 m wide with 0.25 m capitals; the floor is foreshortened far less than a standing face, so it reads at about 13-15 px instead of 8 (estimate). All other labels unchanged | 3 | 4 |

## Missing

### Revision 14 models (environment-artist)

Native scale like the rest of the kit (the floor places them at 1.5), origin at the base centre on the floor, front +Z, long side along X; low-poly storybook shapes, chunky bevels, dark ink outline, matte, no lights, **no text modelled** (words are `Label3D`s in the object scene, bold Fredoka 700, `outline_size` 0). Each gets an object scene in `features/world/scenes/objects/` with a child `Model`.

| Model | Need | Purpose | Native size (placed at 1.5) | Materials | Silhouette | Anchors and collision |
| --- | --- | --- | --- | --- | --- | --- |
| `welcome_mat.glb` | **essential** (R10 fix) | the entrance mat at the lift: the room's readable "WELCOME" | 1.20 × 0.015 × 0.55 (1.80 × 0.02 × 0.83) | field `kraft_body` #b98a52 (coir); a 0.04 border `wood_ink_trim` #5a3a22 (rubber edge); `ink_outline` #5a3217 | a flat rounded rectangle (corner radius 0.03) with a slight bevel, the border a touch thicker than the field, like a real doormat. No fringe, no texture noise | `welcome_mat_title_anchor` (0, 0.016, 0) at the field's centre. Object scene `welcome_mat.tscn`: `Model` and one `Label3D` `Title` "WELCOME", lying flat (rotated -90° about X, top of the word toward -Z), `modulate` `ink_outline` #5a3217, `pixel_size` chosen so the word is 1.08 native wide (1.62 placed, 0.06 margin each end), capitals about 0.17 native (0.25 placed). No collision |
| `tower_model.glb` | **essential** (fills the freed back right; R9) | a scale model of the ByteWorks tower: the building the player climbs, floor by floor | 0.60 × 1.30 × 0.60 (0.90 × 1.95 × 0.90) | plinth `wood_warm` with `wood_ink_trim` base and top edges; plaque `brass` #c9a24a; tower body `paper_warm` #f4ecd8 with window bands `wood_ink_trim`; six chapter bands, each a thin `brass_dark` #8a6a2c ledge; a sage `cloth_sage` #789278 roof garden; `ink_outline` | a square plinth 0.60 wide × 0.60 tall with a brass plaque (0.24 × 0.08) on its +Z face. On top, a slim tower 0.28 × 0.70 × 0.28, stepped in twice toward the top, with rows of small dark windows and six thin ledges marking the chapters; a sage roof garden and a tiny brass spire. No glass case. Readable at the overview as "a model building on a plinth", not as a screen or a trophy | `tower_model_plaque_anchor` on the plaque (no label on floor 1). One box 0.60 × 1.30 × 0.60 at (0, 0.65, 0) |
| `table_plant.glb` | **essential** (R6 front fix) | a small potted plant for a side-table top | 0.30 × 0.40 × 0.30 (0.45 × 0.60 × 0.45) | pot `cloth_terracotta` #b5623f with a `brass` rim; soil `Decor_PlanterSoil`; leaves `leaf_dark`, `leaf_mid`, `leaf_light` (the shell planters' set); `ink_outline` | a round pot 0.16 across and 0.12 tall, with a loose clump of broad low-poly leaves rising to 0.40 and spreading to 0.30. Same leaf language as the shell planters, smaller and rounder | origin at the pot's base centre; it sits on `side_table_top_anchor` (y 0.40). No collision |

The bookcase, binders, leaflets, lamps, cloak mat and plant tables use existing scenes.

### Built models (record)

All placed and measured on the revision 13 build; their briefs are in this file's git history.

| Model | Built in | Notes |
| --- | --- | --- |
| `registration_desk`, `registration_monitor`, `registration_counter` | revision 9 | one `.blend`; the monitor's front panel is 1.45 wide; "REGISTRATION" and "COUNT" are `Label3D`s |
| `badge_stand`, `visitor_sheet` | revision 10 | `Model` and `DropSpot1`-`3`, no collision |
| `badge_token`, `visitor_token` | revision 9 | flat ID card with clip; round sticker |
| `rug`, `low_table`, `side_table`, `floor_lamp` | revisions 1-3 | decor kit |
| `refreshment_station`, `welcome_sign`, `guest_armchair`, `coat_stand`, `brochure_stand` | revision 13 | `welcome_sign` leaves floor 1 in revision 14; its scene stays in the kit |

### Revision 14 build (set-dresser, after approval and the three models)

| File | Change |
| --- | --- |
| `welcome_mat`, `tower_model`, `table_plant` (`.blend`, `.glb`, `.tscn`) | new (environment-artist) |
| `features/gameplay/scenes/levels/floor_01_guest_area.tscn` | apply "Changes from revision 13": delete `Props/DirectorCubicle`, `Props/Welcome/WelcomeSign` and the `Director` node (the user removed it); move `Welcome` and `Cloakroom`; add `WelcomeMat`, `CloakMat`, `RegisterLamps`, `Showcase` and `FrontPlants`; override the rug border on `Seating/Rug` and `Cloakroom/CloakMat`. Remove the now unused external resources (`office_desk`, `office_chair`, `cubicle_partition`, `laptop`, `welcome_sign`). `interactive_objects` does not change |
| `features/world/tests/unit/objects/test_floor_01_props.gd` | `COUNTS`: `floor_lamp.tscn` 2 → **4**, `side_table.tscn` 1 → **3**, `welcome_sign.tscn` 1 → **0**; add `welcome_mat.tscn` **1**, `tower_model.tscn` **1**, `table_plant.tscn` **2**, `storage_shelf.tscn` **1**, `rug.tscn` **2**, `office_desk.tscn` **0**, `office_chair.tscn` **0**, `cubicle_partition.tscn` **0**. `ALLOWED_OVERLAPS`: remove `"DirectorCubicle/Desk+DirectorCubicle/Chair"`. `POSITIONS`: add `"Props/Welcome/WelcomeMat"` (now (-4.75, 0, 0.55), fix round 2) and no `Director` entry; the registration entries follow the amendment and fix round 2. Update the header comment from revision 9 to 14 |
| `features/world/tests/unit/test_room_concept_actions.gd` | none |
| `docs/design/floor-asset-guide.md` | floor 1 row (line ~46): mention `guest_armchair`, the decor and the showcase, and drop ENV-02 (no doorway); floor 1 `Props` table (line ~225): the new groups, no `DirectorCubicle`; the Director's row (line ~150): no longer on floor 1; the `refreshment_station` row already says x 0.30 to 0.60, which this spec now matches |
| `docs/design/rooms/rooms.txt` | floor 1: "revision 14" (line 2 still says "revision 10 built") |
| `features/world/scenes/objects/objects.txt` | the three new object scenes |

## Decisions and open questions

| Item | Decision or question |
| --- | --- |
| **Registration not moved (revision 14, open question)** | The user allowed moving the station, counter and trays. Every move tried breaks something: forward, the counter's front end closes the 1.55 m route past RUN; right, the counter's east side (where C2 is done) comes within 1.2 m of the chairs; left, the lift landing shrinks; back, the station gets smaller in the view and further from the lift. Centring it on the room's axis would mean moving the lounge too. **Recommendation: keep it** and fix R2 with the lamp frame and the toned rug. If the critic still scores R2 under 4, the next step is a centre-line layout that moves `Seating` as a whole (its local chair spots do not change), as a separate revision |
| **Welcome mat instead of the A-frame (revision 14, needs the user)** | The user approved a "WELCOME" sign; the critic found it unreadable (8 px). A standing face is foreshortened to about half from the overview camera, so the A-frame would need a board about 1.5 m wide to read. A floor mat is seen almost square-on, sits exactly where guests arrive, and adds no collision or clutter. **Recommendation: the mat.** Fallback: the environment-artist reworks `welcome_sign` into a wide easel board (face 1.0 native wide, leaning back 35°), placed at the old spot |
| The Director (revision 14, **resolved by the user**) | The spec proposed keeping the Director standing by the showcase; the user removed the character from floor 1 instead (2026-12-27). Pip now reads the Director's note for C3 and asks the C4 Explain question, as the challenge guide says. Nothing in the room depends on the character |
| **Tower model content (revision 14, open question)** | It shows the ByteWorks tower with six chapter ledges and no floor numbers or text, so it never contradicts the level map. **Recommendation: accept**; an art pass may later add a tiny lit floor-1 window if the level map wants it |
| **Rug border recolour (revision 14, check at review)** | Kraft instead of cream lowers the lounge's pull. **Recommendation: accept**, and have the critic compare R2 in the render. Fallback: also deepen the field to #6b856b |
| **Badge stand from behind (revision 14)** | `LampRight` narrows the strip behind the counter's back end; C2 is still done from the east side, unchanged. **Recommendation: accept**; the floor-checker re-measures selection after the build |
| Critic's optional ideas | A wall frame on the panel left of the lesson board: not added, because the panel is only 0.95 m between the pilaster and the board, and the board's frame and the department banner already fill that wall. Something near the armchairs: not added; the lounge already has a low table and a side table, and a footstool would read as seating |
| No seating anywhere new (user rule) | No sofa, bench, stool or footstool: the player sets out the visitors' seats (C3). The removed office chair leaves the eight guest armchairs as the only chairs on the floor |
| Cloakroom (revision 13, adjusted in revision 14 and fix round 3) | First kept behind registration on its own mat and one axis (R1, R3). The user then asked for more room around it, so fix round 3 centres it in the open back-left floor at (-4.6, 0, -3.1), with a bigger mat and the stands 0.92 m apart |
| Accepted in revision 13 | Coffee station centred under the board; wheelchair space a 1.5 m circle at (2.6, 0, 1.8); recycling bin without collision; guest armchairs as a floor-1-only model (`visitor_chair` is shared with floors 2, 3, 6, 8, 9 and 10) |
| Blank start | The count starts as "--" and becomes "0" when the player uses the screen with empty hands: a blank is not a count, zero is |
| One count display | The count lives in the registration screen only; a second display would drift and look redundant |
| Lift door width | 0.82 m at the right door with the trolley across the left one (user decision, revision 9) |
| Prop scale | 1.5 on every group, so one kit scale covers furniture and decor |
