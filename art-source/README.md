# Art source

Editable Blender sources (`.blend`) for BETWEEN LINES assets. Godot ignores this folder (see `.gdignore`), so `.blend` files and source textures here are never imported directly.

Layout mirrors the feature that owns the export:

- `shared/materials/` -> shared material library (`between_lines_materials.blend`) and its source textures
- `player/characters/` -> exports to `features/player/assets/characters/player/`
- `world/characters/` -> exports to `features/world/assets/characters/npcs/`
- `world/environments/` -> exports to `features/world/assets/environments/office/`
- `world/objects/` -> exports to `features/world/assets/objects/`
- `previews/` -> preview renders; `reports/` -> production and QA reports

Export conventions: glTF binary (`.glb`), +Y up, metric scale (1 unit = 1 m), transforms applied, origin at the base centre, lowercase `snake_case` names.
