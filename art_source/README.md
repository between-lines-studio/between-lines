# Art source

This folder holds the editable originals of BETWEEN LINES art: the Blender files and drawings that the game's assets are exported from. The game itself never loads anything in here. Godot only uses the exported files in `features/<feature>/assets/`.

## Why this folder is necessary

The exported `.glb` files are final output. You can't edit a character, fix a mistake or add a new one from a `.glb`. That always starts from the files here.

| What's here | Why it can't be lost |
| --- | --- |
| `.blend` files | The only copy of the shared rig and its `walk` and `idle` animations. Every new character is built by copying an existing `.blend`, so without these no new characters can be made and no existing one can be fixed. |
| Front and back `.svg` drawings | The drawn originals. Changing how a character looks means editing these and rebuilding. |
| `shared/paper_doll/characters.json` | The cast list that tells the build where each character's source is and where its `.glb` goes. |
| Artist reports and export reports | Palettes, recognition cues and design decisions that the reviewers check against. |

If this folder were deleted, the game would still run, but the cast would be frozen: no new floor managers, and no fixes to existing ones.

## Why Godot ignores it

This folder contains a `.gdignore` file, so Godot never scans or imports anything in it. Without it, Godot would try to import every `.blend`, SVG and preview PNG, cluttering and slowing the editor with files the game doesn't use. Don't delete `.gdignore`.

## Layout

The layout mirrors the feature that owns each export.

```text
art_source/
├── .gdignore                  # keeps Godot out of this folder
├── player/characters/<id>/    # player art   -> features/player/assets/characters/player/
├── world/characters/<id>/     # coworkers    -> features/world/assets/characters/npcs/
└── shared/paper_doll/         # cast list and contact shadow
```

Each character folder holds:

- `<id>.blend`: the build, with its textures packed inside;
- `<id>_front.svg` and `<id>_back.svg`: the drawings;
- `<id>_artist_report.md`: palette, recognition cues and checks;
- `export_report.json` and `pieces/parts.json` (older characters): records from the scripts that first built the cast. Nothing updates them.

No PNG renders are kept here. The only PNG is `shared/paper_doll/contact_shadow.png`, which the build uses for every character's floor shadow. Preview renders and contact sheets are made for each review in a temporary folder outside the repository and thrown away afterwards; they can always be regenerated from the `.blend` and `.svg` files.

`ui/main_menu/` holds the title screen scenes. Render `menu_backdrop.blend` to `features/ui/assets/environments/menu_backdrop.png` and `menu_desk.blend` (transparent) to `menu_desk.png` beside it.

When environment or prop sources are added, they go in `world/environments/` and `world/objects/`.

## Working here

- Follow `.agents/skills/between-lines-characters/references/paper-doll-pipeline.md` for the character workflow. The character art team in `.claude/agents/art/` uses this folder.
- Export conventions:
  - glTF binary (`.glb`);
  - +Y up;
  - metric scale (1 unit = 1 m);
  - transforms applied;
  - origin at the base centre;
  - lowercase `snake_case` names.
- Export one character at a time with headless Blender (`-b`). Blender 5.3 crashed when exporting the character rig from an open interactive session.
- `*.blend1` files are Blender's automatic backups. They aren't needed and can be deleted.
