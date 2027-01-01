# Level map: the floor directory

The screen where the player picks one of the 30 floors. It shows which floors are open, approved
or next, and what each floor teaches.

## Purpose

- **Opened from:** the main menu, and from a floor with Esc or B (`FloorEntry`).
- **Leaves to:** the chosen floor after a short lift ride, or the main menu with BACK, Esc or B.
- The map only shows progress and asks to enter. `LevelProgress` decides which floors are open.

## What is on screen

- **Left:** the title, then the SELECTED FLOOR card with GO TO FLOOR right under
  it. At the bottom are the approval card and the BACK sign. The approval card has one spot per floor in its topic's
  colour, and a spot fills in when that floor is approved. The SELECTED FLOOR card reads top to bottom: floor number and level number, room name, state, why it
  can't be entered (only then, in red), concept, what to do. Its minimum height keeps
  GO TO FLOOR in one place for nearly every floor.
- **Right:** one scrolling board. The tree starts at the lobby and climbs to Floor 30. Floors 1-9,
  14, 18, 25, 26 and 28-30 are the main trunk; 10-13, 15-17, 19-24 and 27 are side branches.
  Every floor has four dots beside it. Selecting the floor opens them into its four challenges, and
  the floor that was open closes. The challenges are numbered 1 to 120, the same as on the office
  memo, and climb from bottom to top like the floors.
- **Topics:** every floor belongs to one of five topics, each with its own colour: Values (1-8),
  Decisions (9-13), Loops (14-17), Lists (18-25) and Advanced (26-30). The colour is on the path to the
  floor and inside a locked floor. Hand-drawn doodles on the board, in the same colours, hint at the concept
  taught nearby. They never show an answer.
- **Legend:** the LEGEND button at the right end of the key hints (or L, or Y on a controller) opens a see-through overlay that explains the five topics
  and the five floor states. `blur_behind.gdshader` blurs the map behind it so the text stays readable. The X, Esc, B or a click anywhere closes it.
- **Lobby:** only a drawing of where the path starts. It is faded so it doesn't look like a button.
- The branches are only a drawing. They don't decide what is unlocked.

There are no chapters, no overview zoom and no key card.

## Hierarchy

**What the player should notice, in order:**

1. The next level and GO TO FLOOR.
2. The selected floor's room name and state.
3. The bright path and approved floors.
4. Locked floors, the lobby, BACK, the title and the key hints.

The left side matches the office memo panel on the floors: corrugated brown (`Corrugation`), a dark box with a kraft
border (`RailBox`, the approval card) and a cream card with a dark edge. The board is a see-through dark brown, so the topic colours stand out over the lift. Yellow
buttons have a darker amber edge, not a white one. The selected floor or level has a faint amber glow
behind it (`SelectionGlow`). It is drawn as added light, like a bloom, and the `breathe` animation in
`GlowBreath` slowly brightens and fades it. Keep it dimmer than the yellow buttons. Reduced motion holds it still. The doodles are fainter than the path, so they stay in the
background.

Yellow means "next", "selected" or "go", and nothing else on the board or buttons uses it. The BYTEWORKS INC. stamp is yellow too, to match the main menu. Red is only
for the line that says why a floor can't be entered. Keep the room name the biggest text.

**What is drawn on top of what.** Godot draws nodes in tree order, so a lower node covers a higher one.
There is no `z_index`; keep it that way, because it would also draw over the lift ride.

| Scene | From back to front |
| --- | --- |
| `level_map.tscn` | LiftView, Board, Rail, MapLegend, Entrance, LiftRideHost |
| `floor_tree.tscn` | Ledger, Doodles, Branches, Lobby, SelectionGlow, Floors |
| `floor_stop_left.tscn` | Challenges, Backing, Floor, Badge, NextUpTag |

**How the left side is built.** `Header`, then `Selected` (heading, card and GO TO FLOOR), then
`ApprovalCard`, then `BackButton`. `Selected` takes the free height, which pushes the last two to the bottom.
The coloured line down the card is the floor's topic colour. The card's tape, the BACK sign and the NEXT UP tags are pictures built in `level_map_ui.blend` (`build_rail_art`). The containers'
separation makes the gaps, so there are no empty spacer nodes.

## Files

| File | What it does |
| --- | --- |
| `features/ui/scenes/ui/menus/level_map.tscn` + `level_map.gd` | The whole screen: joins the board, card, buttons and lift ride |
| `components/map/floor_tree.tscn` + `floor_tree.gd` | The board: where every floor and branch is, and scrolling |
| `components/map/floor_stop_left.tscn` + `floor_stop.gd` | One floor with its challenges on the left, reused for every floor. Its `open` animation opens the dots |
| `components/map/floor_stop_right.tscn` | The same floor with its challenges on the right |
| `components/map/floor_card.tscn` + `floor_card.gd` | The SELECTED FLOOR card |
| `components/map/approval_card.tscn` + `approval_card.gd` | How many floors are approved, one spot per floor |
| `components/map/map_legend.tscn` + `map_legend.gd` | The legend overlay |
| `components/map/lift_ride_host.tscn` + `lift_ride_host.gd` | Plays the lift ride and loads the floor meanwhile |
| `features/ui/resources/level_tasks.tres` | One short line for each of the 120 levels, shown on the card |
| `features/ui/resources/themes/level_map_theme.tres` | Every colour, font and texture on the map |

The theme is set on the root of every map scene, so each one shows its design when opened alone.
A new map scene needs the theme on its root and the `map_theme` group, which the large text setting
uses to swap the theme.

The art is in `features/ui/assets/ui/map/` and `features/ui/assets/ui/buttons/`, made in Blender
from `art_source/ui/`. Behind the board is the real lift, `LiftView`
(`lift_view.tscn`, which reuses `lift_ride.tscn`). Its camera slowly looks left, up, right and back,
45 degrees each side, in a 40 second loop (the `look_around` animation). It is drawn at half size, so
it stays soft and cheap. The board covers the whole right side with a 76% dark tint (`MapBoard` in
the theme); don't go below about 70%, or the drawings get hard to read over the window. Reduced
motion holds the camera still, and the lift isn't drawn during a ride.

Bossa nova elevator music plays while the map is open: the `Music` node in `level_map.tscn`, on the
`Music` bus so the Music volume controls it. It fades out during a lift ride. `map_theme.ogg` is
[Buy Something!](https://opengameart.org/content/shop-theme) by CleytonKauffman (CC0, no credit
needed), turned down.

The board has ruled lines like a notebook (`Ledger` in `floor_tree.tscn`), which scroll with the floors.
The left side has cardboard ridges (`Corrugation` in `level_map.tscn`).

The card's room name, concept
and floor objective come from `features/puzzles/resources/puzzles/floors/`, read through
`FloorDirectory`. A level's task is a short line in `level_tasks.tres`; the office memo has the full
steps. The short line sets up the problem and never gives away values, steps or the result. When a
challenge changes, check its line there too, and keep it under about 50 characters.

**To move a floor,** move its node in `floor_tree.tscn`, then edit the points of the `To..` lines
that touch it. **To change a look,** edit the style in the theme. **To move or reword a doodle,** edit it
under `Doodles` in `floor_tree.tscn`; its picture is a `doodle_*.png`. **To change a topic's colour,**
change it in `floor_tree.tscn` (the doodle group, each floor's `topic_color` and each line's
`default_color`) and in `map_legend.tscn`.

## Floor states

`FloorTree` works out each floor's state and `FloorStop` picks the matching theme styles
(`Floor…`, `Challenge…`, `Badge…`, `Tag…`). Each state also has its own badge and word, so colour is
never the only sign.

| State | When | Can enter |
| --- | --- | --- |
| Locked | an earlier floor must be approved first | no |
| Open | unlocked, not approved | yes |
| Next up | the lowest open floor that isn't approved | yes |
| Approved | the floor is approved | yes |
| Not ready | Floors 26-30, whose cards can't run in the game yet | no |

GO TO FLOOR is disabled for a floor or challenge that can't be entered, and the card says why.

## Progress on the map

- **Challenges:** green with a tick is approved, yellow is next, cream is open and dark is locked. On
  a closed floor they are four small dots in the same colours.
- **Path:** bright up to the next floor, dim after it.
- **Fog:** the two floors after the next one stay clear. Later locked floors are dimmed and show only
  their number; the card says "Not reached yet".
- **Approval moment:** coming back from a floor that was just approved, its stamp lands, the path
  brightens and the next floor lights up. It takes under a second, any key or click skips it, and
  reduced motion turns it off. The animations are `approve` and `light_up` in `floor_stop_left.tscn`.

## Unlocking levels

A new profile has only Level 1 open. Solving a level opens the next one, and solving a floor's fourth
level approves the floor and opens the next floor.

**For gameplay:** call this once, when the player solves the level they are in:

```gdscript
FloorEntry.complete_level()
```

It knows which level was entered from the map and returns `OK`, or an error when the floor wasn't
opened from a menu. Nothing calls it yet. The map shows the result when the player comes back.

Approved floors are saved in the profile. Single levels are only remembered until the game closes,
because profiles don't store them yet; the place to add that is `LevelProgress._approved_levels`
and `mark_level_approved`.

**For testing,** open levels in one of two ways. Exported release builds ignore both.

- In `features/progression/resources/progression/dev_access.tres`, tick `unlock_all`, or add level
  numbers (1 to 120) to `unlocked_levels`. Reset it before committing.
- On the level map, until the game closes:

| Key | Result |
| --- | --- |
| F9 | Opens every level, or locks them again |
| F10 | Opens or locks the selected level |
| F11 | Approves the selected level, to see the next one open |

## Controls

| Input | Result |
| --- | --- |
| Click | Selects a floor and opens it, or selects a challenge |
| L, or Y on a controller | Opens and closes the legend |
| Mouse wheel | Scrolls the board |
| Up / Down | Next or previous floor along the branch |
| Left / Right | The floor's challenges, or a side branch where the tree forks |
| Enter, Space, A | Goes to the selected floor |
| Esc, B | Back to the main menu |

Entering from a challenge opens its floor with that challenge on the office memo (Tab shows the
memo). Entering from the floor itself opens its next challenge. When the map opens it
selects the floor just left if it isn't approved yet, otherwise the next floor. The large text
setting scales the theme's text, and reduced motion turns off the scroll and
opening animations and shortens the
ride.

## Lift doors (transition from the main menu)

Two cardboard lift doors printed GOING and UP close over the main menu, the scene changes behind them,
and they open on the map. As they open, the left side slides in and the floors fade in over the lift.

- **Doors:** the `LiftTransition` autoload (`lift_transition.tscn`), which stays alive while the scene
  changes. `change_scene(path)` runs it from any scene. The timing is its `close` animation, played
  backwards to open. No key or click reaches the scenes until the doors have closed and opened again.
- **Map coming in:** the `open` animation on `Entrance/Animation` in `level_map.tscn`, 1 second.
  `map_entrance.gd` plays it, and any key or click skips it without doing anything else.
- **When it doesn't play:** coming back from a floor, which doesn't use the doors, and with reduced
  motion, which changes scene straight away.
- Movement uses `offset_transform`, which changes only how a node is drawn, not the layout.

## Lift ride (transition into a floor)

When the player enters a floor, a short ride in the office lift plays before the floor loads. This
covers GO TO FLOOR, and Enter, Space or A on a floor or challenge. It matches the lift every floor
already has in its left wall.

### Hand-off and refusal

1. The map calls `LevelProgress.check_entry(profile, n)` (existing) **before** anything moves.
   - If the result is not `OK`, there is **no ride**. The floor is LOCKED, NOT READY, or its files
     are missing. The card's note says why, and focus stays where it was.
   - If the result is `OK`, the ride starts.
2. Once the ride ends, or the player skips it, the map calls `FloorEntry.enter(tree, profile, n)`.
   That function still goes through `LevelProgress.try_enter`, which is the only scene change. The
   ride never changes scene itself and never decides entry. If `enter` still fails, the ride is
   removed and the card shows `LOAD_ERROR_NOTE`.
3. While the ride plays, the floor scene preloads with `ResourceLoader.load_threaded_request`, so
   the doors don't open onto a load hitch. `LiftRideHost.finished` hands it to `FloorEntry.enter`.

### Staging

**Chosen approach: a small 3D scene inside the lift car, built from the existing `elevator.glb`.**

`features/world/assets/environments/office/modules/elevator.glb` already holds everything a ride
needs, and every floor shell already places it, so the ride matches the floors with no restyling.
I inspected it in Godot. It contains:

- two separate door leaves, each with glass and brass edge trim;
- the car (floor, red carpet, back, sides, ceiling, lamp, handrail);
- a 10 m shaft;
- the indicator panel. The floor number is the amber `ElevatorFloorNumber` `Label3D` from the room
  shells.

A lift-shaft view from outside was rejected: it shows mostly empty shaft and the player never sees the car they will step out of.

- **Scene:** `features/world/scenes/office/lift_ride.tscn`, owned by world. It is a `Node3D` that
  instances `elevator.glb` unchanged, plus the interior pieces below. It has its own
  `Camera3D` and light. `lift_ride_host.tscn` plays it on top of the map and removes it afterwards.
- **Camera** (checked in renders from `lift_ride.tscn` at 1280×720): x -8.15 (0.08 m from the back
  wall), height **1.40 m**, z 0.9, facing the doors, pitched **up 7°**, vertical FOV **84**. During
  beats 0-3 this frames the header, indicator, both arrows, the doorway and the **whole** button
  panel (all 31 floor buttons, G and B1 included; the old 1.45 m / +10° / FOV 70 cut it to six rows).
  In beat 4 the camera **tilts down to −12°** over the 0.40 s door opening (ease-out), so the
  arrival frame shows the corridor floor tiles and threshold, not only the lit back wall. It never
  travels. It **does shake during TRAVEL** (required): the start jolt as the car departs, the
  travel sway, hum and bumps, and the stop jolt at ARRIVE before the doors open. All of it is on
  the `ShakePivot` parent, so it never touches this pitch tween. With `reduce_motion` the doors stay closed, the tilt does not happen, and there is
  no shake.
- **Look:** the car uses the same cardboard as the rooms, but softer. The `Office_Lift*.tres` materials put
  `office_paper_grain.png` on everything; the doors, walls, frame and ceiling add a faint
  `office_corrugated.png` on top. `lift_ridge_strength.tres` sets how strong those ridges are (its grey:
  black is none, white is full). `lift_ride.tscn` sets the materials on the parts of
  `elevator.glb`, so the elevators on the floors keep their own look.
  `RideViewport` smooths edges with 4x MSAA.
- **Travel cue:** the car doors are opaque from inside, so nothing is seen
  passing. Travel is shown by the indicator stepping and the lit arrow (`Header_ArrowUp`, or
  `Header_ArrowDown` for Floor 25, G → B1), plus the motor sound once it exists. The target floor's
  button on the panel lights from the cut-in and goes out on arrival.
  The button numbers are part of `lift_car_interior.glb`, and the arrow and lit colours are
  `Office_ElevatorArrowOff.tres` and `Office_ElevatorLit.tres`. The script only picks what is lit.
- **Side window:** the car's left wall has a glass window (`lift_car_interior.glb`'s `Window_*`
  pieces); `lift_ride.tscn` hides `elevator.glb`'s wall on that side
  (`Elevator_CarSide01`) and the shaft wall behind it. Outside is `lift_window_backdrop.glb`: six layers of
  cardboard cut-outs (sky and sun, hanging clouds, hills, far blocks, near blocks, the street with the ground
  under it), like the backdrop behind the floors' windows, with `WindowSun` casting real shadows between them.
  Each layer slides with the car's height above the street (`LiftFloors.outside_height_for`: floor × 3 m,
  B1 at −24 m) over the travel beat (sine ease), near layers more than far ones (`view_slides` in
  `lift_ride.tscn`), so going up the city drops past the window into sky and going down to B1 the
  street rises out of view into ground. With `reduce_motion` it jumps straight to the target.
  The layers slant in towards the doors so they stay in front of the open left door leaf, which would
  otherwise show through the window.
- **Arrival view:** `lift_shaft_landing.glb` sits outside the doors and is seen only when they
  open in beat 4. Its `Landing_DoorBackLeft` / `Landing_DoorBackRight` slide open together with the
  car leaves. `Landing_NumberPlate` shows the target number as a `Label3D`.
- **2D layer on top: the ride bar.** `RideBand` in `lift_ride_host.tscn` is one slim bar along the
  bottom, 54 px high, in the same style as the map's hint bar (`MapHintBand`), so the lift stays in view.
  - **Left:** `Floor` ("FLOOR 12", sand) and `Title` ("Escort Checkpoint", Fredoka 22, `cream`), the
    brightest text on the bar. `Status` next to it is empty, and shows "Loading" at the end of the ride.
    It is a **polite live region**; screen readers hear "Taking the lift to Floor 12".
  - **Right:** the keys, with the map's `KeyCap` style: ENTER or CLICK to skip, ESC to go back to the
    map. A controller shows A and B instead.

  No dots between words and no full stops on this bar.

  Nothing else from the menu is shown.

### Sequence (2.8 s total; times are the `ui-engineer`'s tween lengths)

| # | Beat | Time | Picture | Sound | Text cue |
| --- | --- | --- | --- | --- | --- |
| 0 | Cut in | 0.20 s | map fades to the car interior, doors open, landing at G, indicator "G" | — | ride bar: floor, name and the keys |
| 1 | Doors close | 0.50 s | both leaves slide to centre, ease-in-out | `lift_door_close` | — |
| 2 | Travel | 1.20 s | doors stay shut; the indicator steps from G to the target and the direction arrow is lit; **start jolt** at the start, then travel sway, hum and bumps on `ShakePivot` | `lift_motor_loop` (fades in 0.15 s, out 0.2 s) | indicator |
| 3 | Arrive | 0.30 s | indicator holds the target with its amber ▲/▼ arrow switched off; **stop jolt** at the start, settled within 0.30 s, before the doors open | `lift_ding` | the floor's name is already up |
| 4 | Doors open | 0.40 s | car leaves and the landing's `Landing_DoorBackLeft/Right` slide apart together; the camera tilts down to −12° onto the open doorway and corridor floor | `lift_door_open` | — |
| 5 | Hand-off | 0.20 s | fade to `ink`, then `FloorEntry.enter` | — | — |

- **Indicator steps:** the indicator shows at most **8 values**: G, then evenly spaced floors, then
  the target. Floor 3 shows G·1·2·3. Floor 24 shows G·3·6·10·13·17·20·24. Floor 25 shows G·B1.
  Each step is at least 150 ms, which is under 7 changes a second. The steps are amber text
  changes, not light flashes; nothing in the ride changes brightness by more than one gentle fade.
- **The ▲/▼ arrow** next to the number is steady (not blinking) during travel and off on arrival.

### Ride input

- Map input is **locked** only while the ride plays. Focus and map navigation don't respond.
- **Skip:** `ui_accept` (Enter, Space, A) or a mouse click goes straight to beat 5. The sound
  stops, there is no ding, the fade lasts 0.2 s, and the hand-off follows.
- **Back cancels:** `ui_cancel` (Esc, B) stops the ride at any beat before the hand-off.
  - The sound stops and the map is back at once, with focus on the same floor.
  - No progress changes, because entry only happens at the hand-off.
- The map's hint bar is covered; the ride bar takes its place.

### Ride reduced motion

With `reduce_motion` on:

- The map cuts (no fade) to the car with its doors **already closed** and the indicator already on
  the target floor.
- The ding plays at once, the scene holds for 0.6 s, and then the hand-off follows with no fade.
- Nothing slides, steps, eases or shakes. The camera shake (start jolt, travel layers, stop jolt)
  is fully off.
- The total is about 0.6 s, and skip and Back both still work.
- The ding still plays on the `SFX` bus, so it follows the Effects volume and is silent at 0.
- Fades: every fade outside reduced motion lasts at least 0.2 s and goes to `ink`. No frame is ever
  white or full-bright; the "bright warm" landing in beat 4 is the lit car's own colour.

### Ride sound

Audio follows `.agents/skills/between-lines-audio/`: "a gentle … elevator … cue to mark transition
only when the scene visibly changes". The cues are short, warm and mechanical, never alarm-like.

| Cue | File | Status | Bus | Level / notes |
| --- | --- | --- | --- | --- |
| Door close | `shared/assets/audio/sfx/lift_door_close.wav` | **exists** | `SFX` | soft rubber-and-runner slide, about 0.5 s, peak around -12 dBFS |
| Motor hum | `shared/assets/audio/sfx/lift_motor_loop.wav` | **exists** | `SFX` | seamless loop of 1-2 s, low and steady, about 6 dB under the ding; tweened in and out by the player node, never cut hard |
| Ding | `shared/assets/audio/sfx/lift_ding.wav` | **exists** | `SFX` | a single warm bell, about 0.6 s with a natural decay, the loudest cue (around -9 dBFS peak), no second chime |
| Door open | `shared/assets/audio/sfx/lift_door_open.wav` | **exists** | `SFX` | a mirror of the close, 0.4 s |
| UI click on GO TO FLOOR | `shared/assets/audio/sfx/ui_click.wav` | **exists** | `SFX` | unchanged; it plays before the ride starts |
| Menu music | `shared/assets/audio/music/menu_theme.wav` | **exists** | `Music` | fades out over beats 1-2 (1.0 s) and stays off; the floor owns its own audio |

- Every cue plays on the existing `SFX` bus (`default_bus_layout.tres`), so the Effects volume
  in the settings memo (`sfx_volume`, 0-100) applies. At 0 the ride is silent and is still fully
  readable from the picture.
- No cue may raise its own volume above the bus or bypass it.
- **Where they live:** each lift cue is an `AudioStreamPlayer` node in `lift_ride.tscn`;
  `lift_ride.gd` only times them.

### Sound is never the only cue

| Sound | Visible equivalent |
| --- | --- |
| Door close / open | the leaves moving; with `reduce_motion`, the closed doors |
| Motor hum | the indicator stepping and the lit direction arrow |
| Ding | the indicator stopping on the target, the ▲/▼ arrow switching off, and the floor's name on the ride bar |

### Ride accessibility

- The ride bar's live
  label (polite) announces "Taking the lift to Floor 12." once at the start. Nothing is
  announced per indicator step.
- There is no flashing, as described under Indicator steps. The lamp and the landing are steady.
- Text cues are at least 14 px and stay at most the board's size, and `large_text` applies to the
  bar.
- The ride never runs for a refused floor, so a locked floor gives no false sense of progress.

## Open questions

1. **Unlock rule:** levels and floors unlock one after another. Whether side
   branches should unlock on their own is undecided.
2. **Saving progress per level:** only whole floors are saved in the profile today.
3. **Pause menu:** until one exists, `FloorEntry` watches for Esc or B inside a floor.
