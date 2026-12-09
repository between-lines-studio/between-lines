# UI visual verification

Run visual checks when changing UI layout, colors, typography, motion, or component states. Do not claim completion without checking the relevant rendered result.

For shader-backed UI, also inspect the neutral and strongest intended state, confirm text and focus indicators remain crisp, look for banding or filtering artifacts, and verify the effect does not reduce contrast in either target resolution. Confirm moving effects remain subtle and do not flicker during navigation. If no rendered capture was inspected, report that visual shader verification remains outstanding.

1. Run from the project root using the full Godot binary path available in the current environment.
2. Use the project's existing screenshot or playthrough command when one exists. On Windows, invoke Godot directly, for example `& $godot --path . --editor --quit` for an import check. Do not assume `xvfb-run`, `$G`, `--overview`, or `--shots` exist until the repository provides them.
3. Inspect every relevant screenshot for clipping, wrapping, alignment, contrast, focus states, and collisions at 1280×720 and 1920×1080.
4. Recalculate contrast for any new text/color pair.
5. Fix and render again. Keep generated captures out of source unless explicitly requested.

Software rendering may be slow; run scripted shots in the background and inspect their result logs. Coordinate with the game feature workflow when a UI change affects game behavior. Never claim a screenshot or playthrough was inspected unless it was.
