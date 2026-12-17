# Main menu: polish pass

Status: design spec, ready to build. Owner: ui-ux-designer. Builders: `ui-engineer` (all items), `ui-artist` (deferred items only).

Scene: `features/ui/scenes/ui/menus/main_menu.tscn`. Scripts: `features/ui/scripts/ui/main_menu.gd` and `features/ui/scripts/ui/components/office_menu_*.gd`, `office_paper_button.gd`, `menu_coffee_steam.gd`, `menu_manager_stage.gd`.

This pass polishes the current menu. It does not replace it. Keep the dark left rail, the warm illustrated office, the paper-doll staff, `OfficePaperButton` and the Fredoka/Nunito type.

## Purpose

The player has just launched the game, after the developer splash. They want to start, learn what the game is, change settings or leave. They should see the game's name, one obvious way to start, and the office they will work in.

- **Enter:** from `developer_splash.tscn`, or by returning from Settings.
- **Leave:** NEW GAME opens the learning flow (`learning_language_flow.tscn`). LEVELS opens gameplay when it exists. SETTINGS opens the settings surface. EXIT asks for confirmation, then quits.

## Scope

| In this pass | Deferred |
|---|---|
| Rebuild the rail with containers instead of fixed pixel positions (fixes status overflow, title overlap and large text) | Settings screen: separate spec `docs/ux/settings.md`, outlined below. It must ship in the same milestone, because it is the only way to turn on `reduce_motion` and `large_text` |
| Brand stamp, title spacing, caps tracking | Logo lockup asset (box-lid/stamped title art) to replace the title labels |
| New order and grouping, SETTINGS added, ACHIEVEMENTS removed (see open question 1) | CONTINUE item once saves exist |
| Button state colours and contrast, focus ring with ink inner line, focus wrap | Credits screen behind ABOUT |
| EXIT confirmation memo | Walking the manager with a controller |
| Status memo slip with a visible update cue | Screen-reader announcement of the status slip |
| Remove the ad hoc scale tweens; `reduce_motion` path for steam, idle and strolling | Music fade-in, localisation |
| `large_text` reflow on this screen | |
| Footer: WASD hint and version | |
| Rail edge fix, coworker margins, copy fixes | |
| Office backdrop with top bleed, so 16:10 keeps the whole room (`ui-artist`, see "Art needed") | |
| **Needs approval:** input map, audio buses, settings autoload (see "project.godot changes") | |

## Layout

All values are logical pixels at 1280×720. The project uses `canvas_items` stretch with `expand`, so 1920×1080 renders the same layout at ×1.5. **Delete the `scale_factor` code** in `main_menu.gd`, `office_menu_rail.gd`, `office_menu_branding.gd`, `office_menu_action_list.gd` and `office_menu_status_footer.gd`. Its ×1.3 branch never runs, and the fixed `y × scale_factor` positions cause the overlap and overflow bugs. Lay the rail out with a `MarginContainer` and a `VBoxContainer`. Labels wrap, and their heights come from their content. **Every rail and memo `Label` (including keycap letters) gets a `StyleBoxEmpty` "normal" override with all four content margins at 0.** In Godot 4.7.2 a default Label measures 16 px wider and 8 px taller than its text, and without this override the rail is about 733 px standard and 741 px with large_text, which overflows.

```text
x: 0                                         380 (3 px kraft_dark edge)
 ┌───────────────────────────────────────────┐┌─────────────────────────────
 │ pad 20                                    ││
 │  ╭─────────────────╮  brand stamp, -2°    ││   office art (unchanged)
 │  │ BYTEWORKS INC.  │  30 tall             ││
 │  ╰─────────────────╯                      ││
 │ 12                                        ││
 │  BETWEEN           title, 2 lines,        ││
 │  LINES             block ≈ 114            ││
 │ 6                                         ││
 │  Trace the code. Understand the story.    ││
 │ 20                                        ││
 │  CHOOSE YOUR SHIFT                        ││
 │  ───────────────────────────── rule       ││
 │ 12                                        ││
 │  [██████████ NEW GAME ██████████] 52      ││     paper-doll staff
 │  [          LEVELS             ] 44       ││
 │  [        HOW TO PLAY          ] 44       ││        manager
 │ 16                                        ││
 │  [         SETTINGS            ] 40       ││
 │  [           ABOUT             ] 40       ││
 │  [           EXIT              ] 40       ││
 │            (flexible space)               ││
 │  ┌─────────────────────────────────────┐  ││
 │  │ memo slip, only after an action     │  ││
 │  └─────────────────────────────────────┘  ││
 │ 12                                        ││
 │  [W][A][S][D] Walk the office     v0.1.0  ││
 │ pad 16                                    ││
 └───────────────────────────────────────────┘└─────────────────────────────
```

- **Rail:** 380 wide, full height. Content inset is 24 left and 27 right (24 plus the 3 px edge), so content is 329 wide. Buttons are 8 apart within a group.
- **Structure:** one `VBoxContainer` with three children, in order:
  1. A vertical-only `ScrollContainer` (`Upper`), full rail width, with `SIZE_EXPAND_FILL` and `follow_focus` on, holding the upper region (brand through EXIT). The 24 / 27 px insets sit inside it, in a `MarginContainer`, so the 5 px focus ring is never clipped by the scroll area. It takes all the flexible space: the slack below EXIT is its height minus its content's height. It is a safety net and doesn't scroll at the budget below.
  2. A fixed 8 px spacer, the minimum flexible space.
  3. The bottom region (slip and footer), outside the scroll area, so the slip can never be scrolled off-screen.
- **1920×1080:** identical at ×1.5. **1280×800 (Steam Deck)** and taller aspects: the extra rail height goes to the flexible space, and the office shows more ceiling (see Office stage). **Wider aspects (21:9):** the rail stays 380 and the office stage widens. The office art always keeps its aspect ratio and is never stretched.
- **Text wrapping:** every label wraps with `AUTOWRAP_WORD_SMART` inside its container width. No label sets a fixed minimum width.
- **Status copy limit:** at most 64 characters, **and** each message must be measured to fit in 2 lines at 17 px in the slip's 301 px text width (329 minus 2 × 12 padding and 2 × 2 border). A message that measures 3 lines gets shorter copy; the slip never grows past 2 lines.
- **Office stage:** the stage is the area right of the rail (x 380 to the screen edge, full height).
  - **Art scale:** the backdrop is 920×860 at 1× (720 of room plus 140 of ceiling bleed on top, see "Art needed"). Scale it by `maxf(stage_width / 920, viewport_height / 860)`, centre it horizontally on the stage and align its bottom edge to the screen bottom. At 16:9 and 16:10 this fits the art to the stage width, so the whole room shows edge to edge and the extra height reveals ceiling: about 16 art px of bleed at 1280×720 and about 98 at 1280×800. Only aspects narrower than about 4:3 crop the sides, and only aspects wider than 16:9 crop the top.
  - **Staff stage:** the figures' stage rect covers only the room part of the art (art y 0–720), not the bleed: x = 380, y = art top + 140 × scale, width = stage width, height = 720 × scale. The existing `walk_area`, `player_walk_area` and `coworker_spots` fractions keep meaning the same floor.
  - **Steam:** the coffee steam keeps its origin in room coordinates (356, 434), offset by the bleed.
  - **Figure clearance:** every figure, standing or strolling, keeps at least 24 px from the rail edge (x 380) and from the right screen edge, at 1280×720 and 1280×800. Move Pip's home spot to about x 0.11 and narrow the coworkers' `walk_area` to about x 0.11–0.89 so strollers can't cross the margins. Respace the row from there, keeping the gap at the coffee mug (x ≈ 0.39). The engineer measures the outermost figures and adjusts the fractions to meet 24 px. The manager's `player_walk_area` stays at 0.125–0.875.

### Height budget

Heights use line heights measured in Godot 4.7.2 at bold 700: Nunito 12→18, 14→20, 17→24, 19→27; Fredoka 17→22, 52→64. Also measured: Fredoka 14→18; Nunito 15→22 and 18→26. Wrapped lines add 3 px of default `line_spacing`. The subtitle measures 260 px wide at 15 px and 312 px at 18 px, so it is one line in both modes. All rows assume the zero-margin Label override above.

| Row | Standard | `large_text` (text up to 24 px ×1.2) |
|---|---:|---:|
| Top padding | 20 | 20 |
| Brand stamp (14 / 17 px) | 30 | 34 |
| Gap | 12 | 12 |
| Title, 52 px, 2 lines, baselines 50 apart (64 + 50) | 114 | 114 (does not scale) |
| Gap | 6 | 6 |
| Subtitle, one line (15 px / 18 px) | 22 | 26 |
| Gap | 20 | 12 |
| Heading (14 / 17 px) + 6 + 2 px rule + 12 | 18 + 20 = 38 | 22 + 20 = 42 |
| Group 1: 52 + 8 + 44 + 8 + 44 | 156 | 156 |
| Group gap | 16 | 12 |
| Group 2: 3 × 40 + 2 × 8 | 136 | 136 |
| Flexible space (minimum 8) | 31 | 21 |
| Slip, 2 lines (14 / 17 px) + 3 px line spacing + 10 + 10 padding + 2 + 2 border | 67 (2 × 20 + 3 + 24) | 75 (2 × 24 + 3 + 24) |
| Gap | 12 | 12 |
| Footer row (the keycaps set the height: 25×24 standard, 28×26 large) | 24 | 26 |
| Bottom padding | 16 | 16 |
| **Total, without the flexible space** | **689** | **699** |

The subtitle drops from 16 to 15 px so it stays on one line at large text: 19 px measured exactly 329 wide and wrapped, and 18 px is about 312 wide. The engineer must measure it. **If the subtitle still wraps** (+30), apply in order: group-1 secondary buttons go to 40 tall (−8), the slip-to-footer gap goes to 8 (−4), and the heading-to-buttons gap goes to 8 (−4). That brings it to about 708, which still fits.

The budget must fit at 720 without scrolling, and acceptance check 2 verifies it. The upper-region `ScrollContainer` only catches future overflow (localisation, for example), and the bottom-anchored slip stays visible even then.

### `large_text` behaviour

Text up to 24 px scales ×1.2; the 52 px title does not. Button heights stay at 52, 44 and 40, because 20 px text fits inside them. The subtitle-to-heading gap and the group gap drop to 12. Keycaps grow to at least 24×24.

## Components

| Element | Reuse or new | Spec |
|---|---|---|
| Rail panel | Reuse `OfficeMenuRail`, restyle | Fill `sidebar`. **No** top, left or bottom border, because the window edge frames it. Right edge only: 3 px `kraft_dark` (draw as a child `ColorRect` or a border with only `border_width_right`). Shadow `sidebar_edge` at 42%, size 8, offset (5, 0). This fixes the doubled `border_color`. |
| Brand stamp | Reuse `OfficeMenuBranding`, new treatment | "BYTEWORKS INC." Fredoka bold 14 `tape`, tracking +0.04 em. Inside a `StyleBoxFlat`: no fill, 2 px `tape` border, radius 6, padding 8 horizontal and 4 vertical, rotated −2° around its centre. Procedural, no art. |
| Title | Reuse, fix | **One** `Label`, "BETWEEN\nLINES", Fredoka bold 52 `cream`, tracking 2 px. Set `line_spacing` to −14 so the baselines are 50 apart (the title is all caps with no descenders, so the lines don't touch). The block is about 114 tall and its height comes from the content. Font shadow `sidebar_edge`, offset (0, 3), no blur. |
| Subtitle | Reuse | "Trace the code. Understand the story." on one line, Nunito bold 15 (18 with `large_text`) `kraft_light`. |
| Section heading and rule | Reuse | "CHOOSE YOUR SHIFT", Fredoka bold 14 `tape`, +0.04 em, then a 6 gap and a 2 px `paper_edge` rule at 70%. It labels group 1 only. |
| Menu buttons | Reuse `OfficePaperButton`, restyle | See "Button states". Primary: 52 tall, 18 px. Group 1 secondary: 44 tall, 17 px. Group 2: 40 tall, 16 px. All Nunito bold, centred, radius 9. Remove `_animate_hover`, `_animate_press` and `_animate_to`. |
| Status memo slip | Reuse `OfficeMenuStatusFooter`, restyle into a card | Hidden until the first action. After that it **never hides**, and nothing about it runs on a timer. `cream` fill, 2 px `paper_edge` border, radius 12, shadow 3 px down. Padding 12 horizontal and 10 vertical. Nunito bold 14 `ink`, wraps, at most 2 lines. **New-note state:** on every `set_status` call, including the same text again, the border becomes **4 px `tape` with `expand_margin` 2 on all sides**. `StyleBoxFlat` draws its border inside the box, so the expand margin pushes the outer 2 px of the band past the slip's resting edge, onto the rail, where `tape` reads 9.83:1 against `sidebar`. The slip visibly grows by 2 px on every side, which is the non-colour cue. The content margins stay fixed, so the text doesn't move, and layout is unaffected because expand margins don't change the control's size. The border stays in that state until the next player input (a key press, mouse button press, or joypad button press or stick movement above 0.5), then returns to 2 px `paper_edge`. Ignore the event that triggered the update: skip events in the same frame, echo events and releases. |
| Footer | Reuse the footer label, new content | Left: four keycap tags, then "Walk the office" in Nunito bold **14** (17 with `large_text`) `#A8957A`. Right-aligned: the version from `application/config/version`, prefixed "v", Nunito bold **14** (17) `#A8957A`. Remove the tagline "A WARM OFFICE. A MESSY WORK QUEUE.". |
| Keycaps | New, procedural (small helper in the footer) | Sized to their content: the letter plus 4 px horizontal and 1 px vertical padding inside a 2 px border. Measured 25×24 standard and 28×26 with `large_text` (at least 24×24 in both). They set the footer row height. Fill `kraft_light`, 2 px `ink` border, radius 6, Nunito bold 12 (14 with `large_text`) `ink`, 4 apart. **Generate the labels** from the physical keys that `operations_manager.gd` reads: `OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(KEY_W))`, and the same for A, S and D, in that order. AZERTY then shows Z Q S D. Rebuild them when the window regains focus, in case the layout changed. |
| Exit memo | **New** `OfficeConfirmMemo` (`features/ui/scenes/ui/dialogs/`) | It is needed for EXIT here, and the pause screen will reuse it for Restart request and Quit, so build it as a reusable component. A 400 wide `cream` card, centred on the viewport, 2 px `ink` border, radius 12, shadow 3 px down, padding 24. A procedural tape strip (96×24, `tape` at 85%, seeded torn ends, −3°) sits over the top centre. Behind it, a full-screen dim of `sidebar` at 40% covers the rail and the office; it is a `Control` with `MOUSE_FILTER_STOP`, so the rail can't be clicked. Title: Fredoka bold 24 `ink`, +0.04 em. Body: Nunito bold 16 `ink`. Buttons: `OfficePaperButton`, 150×44, **Nunito bold 17** (20 with `large_text`), 12 apart and right-aligned, with STAY (`kraft_light`) on the left and CLOCK OUT (`stamp_red`, 2 px `ink` border) on the right. The card height comes from its content. |

### Button states

Every state has a non-colour cue.

| State | Primary (`stamp_red`) | Secondary (`kraft_light`) | Non-colour cue |
|---|---|---|---|
| Default | Fill `stamp_red`, **2 px `paper_edge` border** (6.91:1 against the sidebar, which fixes the 2.87:1 boundary), cream text | Fill `kraft_light`, 2 px `ink` border, ink text | Shadow 3 px down |
| Hover | Fill `#B13428` (`stamp_red` darkened 0.08). Cream text is 5.59:1, which fixes the 4.32:1 failure. | Fill `#EAD6B0` (`kraft_light` lightened 0.25). Ink text is 11.47:1. | **Lift:** the box and its text move 2 px up, without changing the button's size, and a solid 4 px edge shows beneath the lifted box (its bottom 2 px past the resting edge), like the thickness of the paper. Edge colour: `paper_edge` on `Surface.SIDEBAR` (6.91:1 against `sidebar`), `ink` on `Surface.PAPER` (14.74:1 against `cream`). The edge is flat, with no blur and no transparency, and replaces the soft shadow in this state. Applied instantly, with no tween. The focus ring stays at the resting rect and draws over the edge. |
| Pressed | Fill `#A93226` (darkened 0.12). Cream text is 5.98:1. | Fill `#D5BC8D` (darkened 0.06). Ink text is 8.87:1. | Shadow 0, and text and box shift 2 px down, so the button reads as sunk |
| Focus | Geometry, from the button edge outward: a 2 px `ink` line that fills the outset gap (0–2 px out), then a 3 px `tape` ring (2–5 px out), as `accessibility-motion.md` requires. On the rail, the `tape` ring carries the cue (9.83:1 against `sidebar`). In the memo, the `ink` line carries it (14.74:1 against `cream`), because the `tape` ring against cream is only 1.43:1. | Same | Ring shape |
| Disabled | Not used on this screen. Hide unavailable items instead. | | |

Implement the hover and pressed fills as named constants. Don't use `lightened()` or `darkened()` at runtime. The hover edge is a solid band (for example drawn in `_draw()` or as a second `StyleBoxFlat`), not a `StyleBoxFlat` shadow: the old 3 → 5 px soft shadow in `sidebar_edge` was invisible on the rail, because it is nearly the rail's own colour.

## Order and grouping

1. **Group 1, under CHOOSE YOUR SHIFT:** NEW GAME (primary), LEVELS, HOW TO PLAY
2. **Group 2, 16 below:** SETTINGS, ABOUT, EXIT

ACHIEVEMENTS is removed (see open question 1). SETTINGS is shown only when the settings surface exists, so it never shows a placeholder.

## Input

- **First focus:** NEW GAME on open. Returning from Settings focuses SETTINGS. Closing the exit memo with STAY returns focus to **the rail button that was focused when the memo opened** (EXIT if it was opened by EXIT, or whichever button had focus when Esc or B was pressed).
- **Focus order:** NEW GAME, LEVELS, HOW TO PLAY, SETTINGS, ABOUT, EXIT, then **wrap** to NEW GAME. Up/Down and Tab/Shift+Tab follow this order. Left/Right do nothing on the rail. To build the wrap, set on NEW GAME: `focus_neighbor_top` = EXIT and `focus_previous` = EXIT; on EXIT: `focus_neighbor_bottom` = NEW GAME and `focus_next` = NEW GAME. Set `focus_neighbor_left` and `focus_neighbor_right` on every rail button to itself.
- **Keyboard:** arrows and Tab move focus. Enter or Space activates. **Esc opens the exit memo.** W, A, S and D walk the manager (physical keys in `operations_manager.gd`) and never move focus.
- **Mouse:** hovering shows the hover state but does not move focus. Clicking activates the button and focuses it.
- **Controller:** D-pad and left stick move focus. **A activates. B opens the exit memo** (on the main menu, B does the same as Esc). The manager cannot be walked with a controller in this pass. *Both A and B need the input-map change.*
- **Exit memo:** focus starts on STAY and is trapped in the memo. Build the trap with **both** of these:
  1. On open, store the focused rail button and set every rail button to `FOCUS_NONE`. On close, restore `FOCUS_ALL`, then focus the stored button, or EXIT if no rail button had focus.
  2. On STAY and CLOCK OUT, point `focus_neighbor_left`, `focus_neighbor_right`, `focus_next` and `focus_previous` at each other, and point `focus_neighbor_top` and `focus_neighbor_bottom` at the button itself.

  Left/Right and Tab/Shift+Tab move between the two. **Up/Down do nothing.** Esc, B and a click on the dim area all count as STAY. A click on the dim area never quits.
- **Manager while the memo is open:** WASD input is paused, so the manager doesn't walk behind the dim. It resumes on close.
- **Window close (Alt+F4 or the close button):** quits immediately, with no memo.
- **Input during animation:** never blocked.

## Feedback

| Player action | Visible | Audible |
|---|---|---|
| Activate any button | Pressed state | Existing click (`ButtonClickSfx`) on the **SFX** bus |
| NEW GAME | The scene changes to the learning flow, which starts at the language picker | Click |
| LEVELS, HOW TO PLAY or ABOUT while the feature is still a placeholder | The status slip appears, or updates, with that item's message | Click only |
| Activate the same item again | The slip goes back to its new-note border (4 px `tape`, expanded 2 px past its edge) (and replays the flap in standard motion), so a repeat press is always visible. The border holds until the next input. | Click |
| EXIT, Esc or B | The dim and the exit memo appear | Click |
| STAY | The memo closes and focus returns to the button that was focused when it opened | Click |
| CLOCK OUT | The game quits | None needed |
| First WASD press | The manager walks. The footer hint stays. | None |

Menu music plays on the **Music** bus. It carries no meaning, so it needs no visible equivalent.

**Footer hint visibility:** hide the WASD keycaps and their label while the last input came from a joypad (they would describe a control the player doesn't have). Count a joypad as the last device only on an `InputEventJoypadButton` press or an `InputEventJoypadMotion` with `absf(axis_value) > 0.5`, so stick drift doesn't hide the hint. Show the hint again on the next key press, mouse button press or mouse motion. Hide it with `modulate.a = 0` or by making it invisible while keeping its size, so the row keeps its height and the layout doesn't jump. The version string always stays.

## Motion

| What | Standard | With `reduce_motion` |
|---|---|---|
| Button hover and press | None. The state changes instantly. The old 0.16 s, 0.07 s and 0.12 s scale tweens are removed. | Same |
| Slip appears or updates | **Card flap/hang**, 0.20 s, `TRANS_BACK`, `EASE_OUT`: rotation −4° → 0° around the top centre, alpha 0 → 1 | Instant. The 4 px new-note border (see Components) is the cue in both modes. It doesn't move or run on a timer, so a repeat press is still visible. |
| Exit memo opens | **Panel tape peel**, 0.18 s, `TRANS_CUBIC`: the memo moves 12 px down to its place and fades in, while the dim fades 0 → 40% | Instant |
| Exit memo closes | Instant | Instant |
| Coffee steam | Loops, as now | Hidden, so the mug is static |
| Idle loops on all nine figures | Loop, as now | Each figure holds its rest pose |
| Coworkers strolling | As now | Coworkers stand at their home spots |
| Manager walking | Moves only on player input | Same. Motion the player starts is allowed. |

Only one UI animation plays at a time. If the slip and the memo would overlap, the memo wins and the slip snaps to its end state.

## Accessibility

- Focus order, wrap, the memo trap and first focus are covered under Input. Focus geometry is under Button states.
- Hit targets: the smallest button is 40×329. Keycaps are not interactive.
- Minimum text: only the keycap letters are 12 px. Footer text and slip text are 14 px, which fixes the 13 px status text.
- `large_text`: see Height budget. Nothing clips, there is no scrolling, and the title never overlaps the subtitle because they are stacked in a container.
- State without colour: hover lifts the button 2 px over a solid edge, pressed sinks it, focus adds a ring shape, and the slip appears and then grows a 4 px border that extends 2 px past its edge, onto the rail, and stays until the next input. The slip never hides on a timer.
- Caps tracking: on every caps label, set `FontVariation.spacing_glyph = maxi(1, roundi(font_size * 0.04))`.

### Contrast (pairs not on the verified list)

| Pair | Ratio | Use |
|---|---:|---|
| `cream` on `sidebar` | 14.09 | Title |
| `tape` on `sidebar` | 9.83 | Brand stamp, heading, focus ring |
| `kraft_light` on `sidebar` | 9.64 | Subtitle; secondary button against the rail |
| `ink` on `kraft_light` | 10.08 | Secondary buttons, keycaps |
| cream on `#B13428` | 5.59 | Primary hover |
| cream on `#A93226` | 5.98 | Primary pressed |
| ink on `#EAD6B0` | 11.47 | Secondary hover |
| ink on `#D5BC8D` | 8.87 | Secondary pressed |
| `paper_edge` against `sidebar` | 6.91 | Primary border and slip border (control boundary); hover lift edge on the rail |
| `ink` against `cream` | 14.74 | Hover lift edge in the memo (`Surface.PAPER`) |
| `tape` against `ink` | 10.28 | Focus ring against its inner line |
| `tape` against `cream` | 1.43 | Focus ring in the memo, and the inner edge of the slip's new-note border. Not relied on: in the memo the `ink` line (14.74) carries focus. |
| `tape` against `paper_edge` | 1.42 | Slip new-note versus resting border colour. Not relied on. |
| `tape` against `sidebar` | 9.83 | The slip's new-note cue: the 2 px of border that `expand_margin` pushes outside the slip's resting edge, onto the rail |
| `kraft_dark` against `sidebar` | 2.67 | Rail edge. Decorative only: the rail is separated from the office by value and shadow, not by this line. |

Verified pairs used: `ink` on `cream` 14.74 (slip and memo), `#A8957A` on `sidebar` 5.38 (footer), cream on `stamp_red` 4.91 (CLOCK OUT).

## Copy

| Where | Text |
|---|---|
| Brand | BYTEWORKS INC. |
| Title | BETWEEN / LINES |
| Subtitle | Trace the code. Understand the story. |
| Heading | CHOOSE YOUR SHIFT |
| Buttons | NEW GAME · LEVELS · HOW TO PLAY · SETTINGS · ABOUT · EXIT |
| Slip: LEVELS | The level folders are still empty. |
| Slip: HOW TO PLAY | Read the evidence, rebuild the Work Queue, and watch Pip run it. |
| Slip: ABOUT | A ByteWorks puzzle game about reading code through its results. |
| Footer | [W][A][S][D] Walk the office · v0.1.0 |
| Exit memo title | CLOCK OUT? |
| Exit memo body | This closes Between Lines. The office will still be here. |
| Exit memo buttons | STAY · CLOCK OUT |

The old initial status "Read the notes. Rebuild the Work Queue. See what happens." is removed, because the slip starts hidden. This also removes the "notes" versus "evidence" mismatch. The memo's type and buttons are specified under Components. Each slip message is at most 64 characters and must measure 2 lines or fewer at 17 px in 301 px (see Layout). The longest message, HOW TO PLAY, is 64 characters.

## Data and events

| Item | Status |
|---|---|
| `OfficeMenuRail.action_selected(action)`, `click_requested` | Existing, `office_menu_rail.gd` |
| `OfficePaperButton.activated(action)` | Existing, `office_paper_button.gd` |
| `&"settings"` action id, handled in `main_menu.gd` | Needed, ui |
| `OfficeMenuRail.set_status(message)`: always sets the new-note state (and the flap in standard motion), even when the text is unchanged | Existing, but needs a behaviour change, ui |
| Pause and resume the manager's WASD input while the memo is open (for example `OperationsManager.set_input_enabled(enabled)`), called by `main_menu.gd` | Needed, player (`features/player/scripts/player/operations_manager.gd`) |
| Keycap labels from `DisplayServer.keyboard_get_label_from_physical()` | Existing engine API, used by ui |
| `OfficeConfirmMemo.confirmed`, `OfficeConfirmMemo.cancelled` | Needed, ui |
| `reduce_motion: bool`, `large_text: bool`, and a `setting_changed(key)` signal | Needed, core (`core/scripts/autoload/`). See project.godot changes. |
| A way for a figure to hold its rest pose and stop strolling (for example `set_reduced_motion(enabled)` on `PaperDollWalker`) | Needed. Owned by core and world (`core/scripts/core/paper_doll_walker.gd`, `office_coworker.gd`). |
| Last input device (joypad, or keyboard and mouse) | Needed, ui (`main_menu.gd` `_input`) |
| Version string | Existing project setting, `application/config/version` |

The UI never decides game state. It only shows messages and emits actions.

## project.godot changes (need the user's approval)

1. **Input map, `[input]`:** add Joypad Button 0 (A) to `ui_accept` and Joypad Button 1 (B) to `ui_cancel`. *Why:* without them, a controller or Steam Deck player cannot activate anything or back out (A was tested and does nothing). The accessibility guide requires A to activate and B to close. Overriding a built-in action writes its full event list to `project.godot`, so keep the existing keyboard events. The engineer should also confirm that the left stick drives `ui_up` and `ui_down`, and add it in the same change if it doesn't.
2. **Settings autoload, `[autoload]`:** register `UserSettings` from `core/scripts/autoload/user_settings.gd`. It holds `reduce_motion`, `large_text` and volumes, persists them to `user://settings.cfg`, and emits `setting_changed`. *Why:* the UI, the world characters and later the HUD all read these settings live. The `autoload` folder already exists for this purpose. *Alternative with no project setting change:* a static `class_name` holder. That alternative can't emit change signals cleanly, so I don't recommend it.
3. **Audio bus layout:** add Music and SFX buses under Master, then assign `MenuMusic` to Music and `ButtonClickSfx` to SFX in the scene. *Why:* the volume sliders in Settings need separate buses, and today both sounds play on Master. If the layout file is saved at the default path `res://default_bus_layout.tres`, Godot loads it with **no** `project.godot` line. If it lives under `core/data/configurations/`, it needs `audio/buses/default_bus_layout`. I recommend the default path. It still adds a project-level file, so it needs approval.

No change to stretch mode or aspect. Keep `canvas_items` and `expand`.

## Settings surface (outline only, full spec deferred to `docs/ux/settings.md`)

- **Presentation:** the rail content swaps to the settings list, so the office stays visible. There is no separate full-screen page. BACK, Esc and B return to the menu with SETTINGS focused.
- **Sections:** DISPLAY (window mode: Windowed or Fullscreen), SOUND (Music and Effects volume, 0–100 in steps of 10), ACCESSIBILITY (Reduce motion, Larger text), CONTROLS (a read-only list: WASD walk, E interact, Q drop, Esc pause).
- **Behaviour:** every change applies immediately and saves on change. Larger text reflows the rail live. There is no Apply button.

## Art needed

The brand stamp, tape strip, keycaps and slip are all procedural (`StyleBoxFlat` or `_draw()`), as `design-system.md` prefers. One asset change is needed in this pass.

**Office backdrop top bleed, for the `ui-artist`:**

- **File:** `features/ui/assets/environments/menu_office_dressing.svg`, edited in place (same path, same import).
- **Size:** change the root to `width="920" height="860" viewBox="0 -140 920 860"`. Room coordinates don't move: the existing room stays at y 0–720, and the new bleed is y −140 to 0.
- **Existing content:** don't edit, move, rescale or reorder any existing element, gradient or id. The bottom 720 px (y 0–720) must render pixel-identical to the current file. Elements that already run past y 720 (the floor tiles) stay as they are; the viewBox still ends at 720.
- **What goes in the bleed (y −140 to 0), and nothing else:**
  - A plain walnut ceiling continuing the existing dark band (`#4A2E1A`, the colour of the y 0–22 band), so the join at y 0 is seamless, with no line or gradient step there.
  - Two or three flat ceiling joists running across the full width, in the existing `url(#timber)` fill with a 3 px `#5A3820` outline, evenly spaced, the lowest ending at least 20 px above y 0 so the existing header stays the strongest line.
  - Optionally, one small pendant lamp cord and shade hanging from a joist, in the existing timber and `#FFD88A` lamp colours, kept above y −10 and away from x 0–40 (the rail shadow falls there).
  - No new characters, text, signage, windows or light sources that change the room below. The bleed is quiet: it is seen only on 16:10 and taller screens.
- **Bounds:** every new element lies entirely within y −140 to 0 and x 0 to 920. Add the new elements after the existing `#wall` rect and before the existing ceiling band, so nothing new draws over the room.
- **Style:** thick dark-brown outlines and flat warm fills, per the art direction skill. No blur.
- **States:** one.
- **Use:** the main menu backdrop, scaled as described under Layout, Office stage.
- **Check:** render the old and new files at 920×720 over the room area (new viewBox `0 0 920 720`) and confirm a zero-pixel difference.

**Deferred, for the `ui-artist`:** `features/ui/assets/ui/title/between_lines_logo.svg`, a title lockup of about 330×120 at 1×, cream Fredoka-style lettering on a transparent background, with an optional kraft box-lid or tape accent, readable on `sidebar`. It needs a single state. It would replace the title label and fulfil the guide's "box-lid / stamped title". Ship it only with a text fallback for `large_text` and localisation.

## Acceptance checks

1. At 1280×720 and 1920×1080, every label in the rail stays inside x ≤ 353 (×1.5 at 1080). Each slip message wraps to at most 2 lines.
2. "LINES" sits at least 6 px above the subtitle in both text modes. With `large_text` on at 1280×720, with the slip showing, the subtitle is on one line, nothing overlaps, the footer's bottom edge is at or above y = 704, and the upper region's slack, measured as the `Upper` ScrollContainer's height minus its content's combined minimum height, is at least 0 (so the full gap below EXIT, slack plus the fixed 8 px spacer, is at least 8). With SETTINGS shown, the totals without the flexible space are 689 standard and 699 large_text (slack 23 and 13). With SETTINGS hidden, as in this pass, the slack measured 71 and 61. Every rail Label uses the zero-margin `StyleBoxEmpty`, and the upper-region ScrollContainer doesn't scroll.
3. The rail has a kraft_dark edge on the right only. There is no border on the top, left or bottom.
4. At 1280×720 and 1280×800, the office art shows the whole room edge to edge (corkboard, `</>` sign, shelf and plant all uncut), with ceiling bleed above it at 16:10 and no gap at the top. Every figure, including while strolling, is at least 24 px from the rail edge and from the right screen edge.
5. Hovering NEW GAME moves it 2 px up over a solid `paper_edge` edge that is plainly visible on the rail, and hovering LEVELS does the same. Hovering STAY in the memo shows an `ink` edge. No button changes scale on hover or press, and nothing tweens.
6. Keyboard: Down and Tab from EXIT wrap to NEW GAME; Up and Shift+Tab from NEW GAME wrap to EXIT. With LEVELS focused, Esc opens the memo with STAY focused. In the memo, Up and Down do nothing, and Tab never reaches a rail button. Esc closes the memo with LEVELS focused again. WASD doesn't move the manager while the memo is open.
7. Controller (with the input map approved): A activates NEW GAME. B opens the memo. B closes it.
8. Pressing LEVELS twice shows the new-note border, expanded 2 px past the slip edge, twice, both with standard motion and with `reduce_motion` on. The border stays until the next input, and the slip never disappears on its own.
9. With `reduce_motion` on, there is no steam, every figure is still, the slip doesn't rotate, and the memo appears instantly.
10. A joypad button press or a stick push past 0.5 hides the WASD hint, and stick drift below 0.5 doesn't. A key press or mouse input restores the hint. The footer row doesn't change height. The version string shows "v0.1.0" at 14 px.
11. With an AZERTY layout, the keycaps read Z Q S D. With `large_text` on, every keycap is at least 24×24.
12. The click plays on SFX and the music on Music, as the audio bus panel shows during a run.
13. Exactly one `stamp_red` button shows on the rail, and exactly one in the memo.

## Accepted build deviations

Reviewed against renders at 1280×720, 1920×1080 and 1280×800. These are now part of the spec.

| Deviation | Why it is accepted |
|---|---|
| A fixed 8 px spacer; the `Upper` ScrollContainer takes the flexible space | Same result on screen; the minimum gap is still 8 px (see Layout, Structure) |
| Full-width scroll area with the 24 / 27 px insets inside it | Keeps the 5 px focus ring inside the scroll area's clip |
| Brand stamp, keycap letters and version don't wrap | Short, fixed strings; the stamp takes its width from its text |
| W keycap measures 26×24 (others 24×24; 28×26 with `large_text`) | Sized to content, and at least 24×24 as required |
| Office art bottom-aligned on the stage | Keeps the floor in view; the scale rule is now under Layout, Office stage |
| Manager's `player_walk_area` narrowed to x 0.125–0.875, coworkers respaced | Keeps the manager clear of the screen edge; the row is respaced again for the 24 px rule |
| Exit memo gaps: title to body 8, body to buttons 24 | The spec didn't set them; they read well |
| Esc, B or a click on the dim closes the memo with a click | They count as STAY, which clicks; the memo closing is the visible equivalent |

## Open questions

1. **Remove ACHIEVEMENTS?** I recommend removing it. It is an empty placeholder, the demo has two challenges, and an achievement list pulls toward the "no heavy scoring" invariant. Steam shows achievements in its own overlay. Keeping it also breaks the large-text height budget.
2. **Esc and B open an exit confirmation on the main menu?** I recommend yes. It is safe because STAY is the default focus.
3. **Guide: secondary button colour.** `components.md` says `#6B5A45`, while the menu uses `kraft_light`. I recommend this wording: "Secondary buttons use `kraft_light` with ink text on dark surfaces." `#6B5A45` would then be unused on menus, so don't create a third variant.
4. **Guide: primary border on dark surfaces.** I recommend adding: "On `sidebar`, the primary button's 2 px outline is `paper_edge` so its boundary reaches 3:1."
5. **Guide: title treatment.** I recommend this wording: "The title uses a stamped company mark and a cream display title; the box-lid motif is reserved for the logo lockup and key art."
6. **Guide: looping decoration.** `accessibility-motion.md` forbids looping decoration, yet the menu's steam and idle loops are world ambience. I recommend adding: "Ambient world animation behind the UI (steam, idles, strolling) may loop; it stops under `reduce_motion`."
7. **Guide: sidebar width.** `design-system.md` gives 360 px at 720p and 420 px with ×1.15 type at 1080p. Under `canvas_items` stretch, 1080p is simply ×1.5. I recommend noting that the menu rail is 380 logical px and that the 420 px rule applies only to a non-stretched HUD, if one exists.
8. **Settings layout: swap the rail content, or show a centred clipboard?** I recommend the rail swap, because it is consistent with "the interface frames the office".
