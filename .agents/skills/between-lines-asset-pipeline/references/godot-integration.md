# Godot 4.7 asset integration

Use this guide after an export has passed `asset-production.md`. Reconcile every instruction with the actual owning scene.

## Project preflight

Read `project.godot` and inspect the target scene before changing anything. The project declares Godot 4.7, GL Compatibility, a 1280×720 viewport, canvas-item stretch, and Jolt Physics. Keep those settings unchanged for an asset task. The current entry scene and available assets may differ from an archive or reference package.

Confirm ownership with `rg --files features shared`. Keep UI assets under `features/ui/assets/`, world assets under the owning `features/world/assets/` family, player assets under `features/player/assets/`, and genuinely reused media under `shared/assets/`. Preserve existing referenced paths.

## Image imports

Copy or export the source file into the owning asset directory and let Godot create or update its `.import` metadata. Do not hand-edit generated import files unless a specific import option is required and the reason is recorded.

- PNG is the default for transparent raster sprites, illustrations, and sprite sheets.
- SVG is appropriate for simple logos, icons, and scalable flat marks when the target node supports the imported texture.
- JPG or WebP is appropriate for opaque artwork only after checking the project's supported import path and visible compression quality.
- Keep filtering and mipmaps appropriate to the display. Use padding and region separation when filtering can sample a neighboring sprite.
- For UI textures, check the actual stretched display size. For 3D textures, check tiling, UV density, compression, and lighting response.

Reopen the target scene after import and check the file in the FileSystem dock or through the editor's import status. A present `.import` file alone does not prove that the asset renders correctly.

## Choose the node by use

### One 2D image

Use `Sprite2D` for a world-facing image. Set `texture`, then inspect `centered`, `offset`, `scale`, and `region_enabled` against the intended pivot and baseline. Use a `TextureRect` for UI layout where anchors, stretch mode, and container sizing should control placement.

### Multiple animation frames

Use `AnimatedSprite2D` with a `SpriteFrames` resource. Add frames with equal dimensions, keep a stable pivot and baseline, set the intended animation speed and loop mode, and preview the animation in the target scene. Use atlas regions or a sprite sheet only when the frame grid is stable and documented.

### Nine-slice UI art

Use `NinePatchRect` for panels or buttons whose borders must remain stable while the center grows. Set patch margins from the source artwork, choose the correct axis repeat mode, and inspect the smallest and largest expected size.

### 3D office assets

Use the existing mesh and material convention for the owning world scene. Assign textures to the correct material slots, check UVs, roughness, transparency, shadow behavior, origin, and scale, and keep collision changes separate unless interaction implementation was requested. Do not turn a 3D office asset into a flat `Sprite2D` merely because the source was generated as an image.

## Reusable scenes

Create a `.tscn` when the asset needs a stable root, child nodes, materials, animation, labels, or repeated placement. Choose a root that matches the use, keep child names descriptive, expose only properties callers need, and assign resources through the scene. Keep the scene beside the owning feature's scenes and use `res://` references that match the project structure.

Do not add collision shapes, signals, input handling, or gameplay state for an art-only request. If implementation is requested, add the smallest feature-owned integration and validate node paths and references.

## Preview and validation

Inspect the asset at native size and intended gameplay size in a representative existing scene. Check silhouette, transparency, crop, text, frame order, pivot, clipping, material response, shadow direction, and contrast beside neighboring assets.

For a project validation pass, use the installed full Godot executable from the project root with an editor import check such as:

```powershell
& $godot --headless --editor --path . --quit
```

Replace `$godot` with the actual executable path available in the environment. Use the project's normal playthrough or screenshot workflow when it exists. If no representative scene or Godot executable is available, report that limitation instead of claiming visual verification.

After validation, inspect `git diff --check`, confirm that only intended asset, scene, and generated import files changed, and check for broken `res://` references. Never commit `.godot/` cache files or temporary captures.
