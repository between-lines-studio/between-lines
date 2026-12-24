---
name: between-lines-characters
description: "Create or adapt original BETWEEN LINES characters, character portraits, layered cardboard figures, expressions, and visual variants in the game's established style."
---

# BETWEEN LINES — Character Creation

For production and Godot handoff, also read `between-lines-asset-pipeline/references/asset-production.md` and `between-lines-asset-pipeline/references/godot-integration.md`.

Use this skill to design, generate, revise, or review player and non-player character visuals for BETWEEN LINES. The character standard here was distilled from the character look definitions, paper-doll artwork, and gameplay captures in the ZIP supplied for the skill's creation. The written rules are self-contained; do not require that ZIP to be present for later work.

The native game look is a chibi employee built as a layered cardboard card like the OM and Pip: the flat outlined SVG art printed on solid kraft-walled slabs with raised art layers, shown inside a warm 3D office. Each character is designed first as outlined front and back SVG reference sheets, then modelled in 3D; characters not yet converted are still flat cards. Create characters that read as friendly coworkers at gameplay scale, not realistic humans or generic fantasy heroes. Keep identity in a small set of distinctive, reusable traits.

## Reference guides

- [Character identity](references/character-identity.md) — roles and identity anchors for the established cast.
- [Visual style](references/visual-style.md) — shape language, palette, linework, and finish.
- [Character modeling](references/character-modeling.md) — proportions, view, silhouette, and output framing.
- [Expressions and emotions](references/expressions-and-emotions.md) — readable facial and pose acting.
- [Character animation](references/character-animation.md) — restrained movement and acting loops.
- [Character consistency](references/character-consistency.md) — checks for new designs and variants.
- [Paper-doll pipeline](references/paper-doll-pipeline.md) — piece format, layered-card standard and proportion rule, shared rig and animations, build steps and owners, Godot import.
- [Cast summary](references/cast-summary.md) — every fixed character's hair, main colour and accessory, plus reserved looks.

## Creation workflow

Start by identifying the character's established name and role, intended use, required views/poses, output dimensions, pivot, baseline, and format. Inspect any existing character asset and owning scene before changing its identity. Write a compact design brief with silhouette, skin/hair/clothing colors, signature feature, and emotional tone. Create the neutral front-facing version first, then add only the requested expressions, views, or poses. Prepare the SVG reference sheets with a stable canvas and foot baseline, build the 3D model and integrate it through the existing character scene (see the pipeline page), and review at native size and gameplay display size. Revise anything that becomes ambiguous or visually merges with the office.

Keep visual creation separate from game behavior. A character scene or animation resource may be created when integration is requested, but do not add gameplay logic, input, collision, or new runtime dependencies. Preserve user edits and report the files, views, node/resource setup, and checks performed.
