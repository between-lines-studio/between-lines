# Paper-doll pipeline

This page sets the shared format and workflow for every BETWEEN LINES character cutout. Every character uses the same rig, joints and stop-motion animations as the Operations Manager, so one Godot animation setup drives the whole cast.

This page is the source of truth for the workflow. `art_source/shared/paper_doll/README.md` only points here.

## Where the files live

The editable art lives in `art_source/` at the repository root. Its `.gdignore` file keeps Godot from importing it, and `art_source/README.md` explains why the folder is needed. Paths on this page are relative to the repository root.

| Path | Holds |
|---|---|
| `art_source/player/characters/<id>/` | Player art. Exports to `features/player/assets/characters/player/`. |
| `art_source/world/characters/<id>/` | Coworker art. Exports to `features/world/assets/characters/npcs/`. |
| `art_source/shared/paper_doll/characters.json` | The cast list: each character's name, role, source folder and `.glb` export path. |
| `art_source/shared/paper_doll/contact_shadow.png` | The shared contact shadow. |

Export conventions:
- glTF binary (`.glb`);
- +Y up;
- metric scale (1 unit = 1 m);
- transforms applied;
- origin at the base centre;
- lowercase `snake_case` names.

## Steps and owners

| Step | Owner | Output |
|---|---|---|
| 1. Draw the front and back in the piece format | character-artist | `<source>/<id>_front.svg`, `<id>_back.svg` |
| 2. Check the art against the piece format | character-artist | `<source>/<id>_artist_report.md` |
| 3. Build in Blender from an existing character's `.blend`, keeping its rig and animations | blender-technical-artist | `<source>/<id>.blend` |
| 4. Export | blender-technical-artist | `.glb` at the path in `characters.json` |
| 5. Preview | blender-technical-artist | Renders in a temporary folder outside the repository, not kept |
| 6. Review | asset-reviewer | pass or fail for each checklist item |

Build notes:
- The repository holds no Python scripts, so the build is done in Blender itself.
- The finished `.blend` files are the only source for the rig and animations. Don't delete them, and keep their textures packed inside.
- Export one character at a time with headless Blender (`-b`). Blender 5.3 crashed when exporting this rig from an open interactive session.
- The existing `export_report.json` and `pieces/parts.json` files were written by the scripts that first built the cast. They are records only, and this workflow doesn't update them.

## Piece format

The canvas is 192 × 256 px. The body axis sits at x = 96 and the shoe soles on y = 249, and the whole canvas is 1.32 m tall in game.

```
<g id="backing" transform="translate(5 4)">  leg_r leg_l body arm_r arm_l head
<g id="art">                                 leg_r leg_l body arm_r arm_l [chest] head
```

- **Group order is the paper layering.** `chest` is optional: it holds details drawn over the arms that move with the body, such as a badge.
- **Sides are the character's own.** In the front view, `arm_r` is on the image left; in the back view it is on the image right.
- **Shared joints** (front-view px):
  - neck (96, 114);
  - shoulders (66, 120) and (126, 120);
  - hips (89, 180) and (116, 180).
- **No contact shadow in the art.** The 3D shadow comes from `contact_shadow.png`.
- **Line and backing:** ink outline `#4A2A14` at 4 px in the art and 5 px in the backing; kraft backing `#B98A52`.

The reference art is `art_source/player/characters/operations_manager/operations_manager_front.svg` and its `_back.svg`.

## Rig and animations (the same for every character)

- **Bones:**
  - `root` → `body` → `head`, `arm_r`, `arm_l`;
  - `root` → `leg_r`, `leg_l`.
- **glTF animations:**
  - `walk`: 8 poses, each held for 3 frames at 24 fps, in a 1.0 s loop;
  - `idle`: 2 poses, each held for 24 frames, in a 2.0 s loop.
- **Samplers:** all are STEP, so poses snap like stop motion.
- **Facing:** the front faces glTF +Z, which is Godot's model front.

## Godot import

On first import, Godot sets each new character's `.glb.import` to extract textures (`gltf/embedded_image_handling=1`), which dumps about 25 PNGs next to the `.glb`. Set it to `3` instead (embed, as in `operations_manager.glb.import`) and delete any extracted PNGs, so every character keeps its textures inside its `.glb`.

In game, each character is a scene whose root uses the `PaperDollWalker` script (`core/scripts/core/paper_doll_walker.gd`), with the `.glb` instanced as a child named `Visual`:
- the player is `features/player/scenes/player/operations_manager.tscn`;
- coworkers are `features/world/scenes/npcs/<id>.tscn`, using `OfficeCoworker`.

The `walk` and `idle` clip names are part of that contract.
