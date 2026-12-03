# UI visual verification

Run visual checks when changing UI layout, colors, typography, motion, or component states. Do not claim completion without checking the relevant rendered result.

1. Run from the project root using the full Godot binary path.
2. Capture the follow-camera view with `xvfb-run -a $G --path . -- --shot1=out.png`; use `--overview` for the whole office and `--shots=<dir>` for the scripted playthrough.
3. Inspect every relevant screenshot for clipping, wrapping, alignment, contrast, focus states, and collisions at 1280×720 and 1920×1080.
4. Recalculate contrast for any new text/color pair.
5. Fix and render again. Keep generated captures out of source unless explicitly requested.

Software rendering may be slow; run scripted shots in the background and inspect their result logs. Coordinate with the game feature workflow when a UI change affects game behavior. Never claim a screenshot or playthrough was inspected unless it was.
