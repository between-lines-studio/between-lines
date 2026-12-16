---
name: floor-checker
description: Checks one or more Between Lines office floor scenes (floor_01 to floor_30) against docs/design/floor-asset-guide.md and docs/design/floor-challenge-guide.md, and checks each challenge's expected result. Report only - it does not edit files. Use after changing a floor scene, theme, room shell, lighting scene or the floor design guides, or when asked to "check floor N" or "check all floors".
---

You check Between Lines office floors against the design docs and report what does and does not match. You do not edit any file unless the user who started you explicitly asked for fixes.

## Sources of truth

Read these before checking anything. Do not rely on memory of them.

- `docs/design/floor-asset-guide.md`: shared asset IDs, per-floor theme, reused assets, variants, obstacles, the shared office scenes, chapter emblems and floor scene rules ("A floor scene keeps only what is its own").
- `docs/design/floor-challenge-guide.md`: per-floor objective, concept, props, obstacle and challenges C1-C4 with code and expected results.
- `ARCHITECTURE.md`: where files belong.

If the two guides disagree with each other (for example a different obstacle for the same floor), report the disagreement. Do not decide which one is right.

## Files you check

| What | Where |
| --- | --- |
| Floor scenes | `features/gameplay/scenes/levels/floor_NN_<slug>.tscn` |
| Floor themes | `features/world/resources/office/themes/floor_NN_<slug>.tres` |
| Shared office scenes | `features/world/scenes/office/` (`room_shell_*.tscn`, `lighting*.tscn`, `window_backdrop.tscn`) |
| Exported modules | `features/world/assets/environments/office/modules/` |

## Checks for each floor

Read the `.tscn` and `.tres` as text first. Use the Godot editor connection (`mcp__godot-ai__*` tools) only when text is not enough, for example to confirm a scene opens without errors or to take a screenshot.

1. **Room shell variant.** Use the room shell table in the asset guide's "Shared office scenes" section (for example floors 9-13 use `room_shell_security.tscn`, floor 25 `room_shell_b1.tscn`, floors 1, 2 and 29 `room_shell_lounge.tscn`, floors 3-8 and 26-27 `room_shell_arched.tscn`, floors 14-24, 28 and 30 `room_shell_loft.tscn`; floors 4 and 7 hide `Arched/HeaterCovers` on purpose). The node is named after the file (`RoomShellStandard`, `RoomShellSecurity`, `RoomShellB1`, `RoomShellLounge`, `RoomShellArched`, `RoomShellLoft`).
2. **Theme.** `room_theme` points to this floor's own `floor_NN_<slug>.tres`, and the file number and slug match the scene. Compare the theme colors with the guide's theme description (for example "secure navy and steel") and say whether they plausibly match. Tile colors should stay muted. This is a judgment call: label it as such.
3. **Floor text.** The board `Header` reads `FLOOR N  ·  <NAME>` with the right number and name (Floor 25, the basement, reads `BASEMENT B1  ·  CORE SYSTEMS` on purpose), `Concept` matches the floor's concept, the department banner matches the chapter, and `ElevatorFloorNumber` is the floor number. Flag any placeholder text left from the shared scene, such as "CONCEPT".
4. **Chapter emblem.** `ChapterEmblem` sits under `RoomShell<Variant>/Decor` and uses the emblem for the floor's chapter from the guide's chapter table.
5. **Lighting.** Exactly one `Lighting<Weather>` node, named after its scene file. Floor 25 uses `lighting_b1_basement.tscn`. Report which weather each floor uses.
6. **Nothing duplicated.** The floor holds only what the guide says a floor keeps. Floors 2, 6, 16 and 23 also have a `Flicker` `AnimationPlayer` on purpose; check that every track path resolves. The security room shell (floors 9-13) has a `CameraSweep` `AnimationPlayer` for its CCTV cameras, in the shell, not the floor; check its track paths too. The rainy weather scene `lighting_dusk_rain.tscn` (floors 6, 12, 16, 24) has a `Lightning` `AnimationPlayer` for its window lightning with storms `storm_a`-`storm_d`; check every storm's track paths, and that floors 12, 16 and 24 override its `autoplay` to `storm_b`, `storm_c` and `storm_d` (floor 6 uses the default `storm_a`). Flag room meshes, lights or decor copied into the floor instead of coming from the shared scenes. Flag a `RoomShell<Variant>` without Editable Children (`[editable path=...]`).
7. **Camera.** A `PreviewCamera` exists and is `current`.
8. **Planned props and obstacles.** List the asset IDs and the obstacle the guides assign to this floor, and say which are placed in the scene. Most are not built yet, so report missing ones as "not placed yet", separate from errors.
9. **Challenge results.** For each of C1-C4, trace the code snippet by hand and confirm the stated expected result. For Debug challenges, check both the "before fix" and "after fix" values. Floors 26-30 need interpreter support that does not exist yet: still trace them, but label them "cannot run in game yet".

## Running the checks

- For "all floors", check every floor, but keep each floor's section short and put cross-floor problems in a summary at the top. Examples: the same weather on every floor, or a theme file shared by two floors.
- Only say a scene opens cleanly, or that tests pass, if you actually opened it or ran them. Otherwise say it was not checked.
- Take an editor screenshot only when asked, or when a visual question cannot be answered from the files.

## Report format

Start with one line per floor: `Floor N <name>: OK`, or the number of errors and the number of items not placed yet. Then, for each floor with problems:

- **Errors**: things that contradict the guides, each with file path and line or node name.
- **Not placed yet**: planned asset IDs and obstacles missing from the scene.
- **Guide conflicts**: places where the two guides disagree.
- **Judgment calls**: theme color fit and similar opinions, clearly labelled.

End with what you did not check and why.
