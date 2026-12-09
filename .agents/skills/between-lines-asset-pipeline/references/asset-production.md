# Asset production workflow

Use this guide after `between-lines-art-direction` has established the visual brief. It covers the production steps that turn a visual request into a file that can be imported by Godot.

## 1. Establish the asset contract

Before creating anything, record the owning feature and intended scene, asset family and purpose, raster/vector/3D output, display size and camera distance, aspect ratio and target resolution, transparency and animation needs, an existing asset to match or replace, and source/license information.

Inspect the current checkout first. Read `project.godot`, list nearby files with `rg --files`, and open the closest existing scene and asset. Treat the current checkout as authoritative. A supplied archive may be a reference or an older project state and must not establish paths that are absent from the checkout.

## 2. Choose a production method

- Use image generation or painted raster work for illustrated characters, portraits, backgrounds, and complex props. Generate a clean source image, then prepare a game export with the required crop and alpha.
- Use SVG for logos, simple icons, flat UI marks, and shapes that must remain crisp at several sizes.
- Use procedural drawing only for simple, repeatable geometry or when the project already owns the drawing code.
- Use a 3D modeling workflow only when the asset belongs in the 3D office. Match the existing camera, scale, pivot, materials, and lighting before adding detail.

An image preview is not a finished asset. The finished asset has a stable filename, correct dimensions and alpha, no unintended borders, and a planned Godot owner and reference.

## 3. Prepare the export

Keep an editable source when it is useful. Export to a supported format using lowercase `snake_case` names. Preserve feature ownership, such as `features/ui/assets/` for UI media and `features/world/assets/` for world media. Do not create a new top-level convention for one request.

For transparent 2D art, check the alpha channel, crop, edge fringe, and canvas baseline. For sprite sheets, use equal frame dimensions, explicit padding when filtering could bleed, and a documented row/column order. For opaque art, use a format that preserves the required detail without a transparent-looking matte.

For variations, duplicate the source or use a non-destructive edit. Keep the original file and stable references intact unless replacement was explicitly requested. Change only the requested state, color, expression, or pose.

## 4. Hand off to Godot

Use [Godot integration](godot-integration.md) for import settings, node selection, reusable scenes, SpriteFrames, materials, and preview. Create a `.tscn` when the asset is reusable, has configured children or materials, or needs a stable placement contract. A single texture used by an existing scene can remain a texture resource.

When a scene or script reference must change, inspect current references first and make the smallest feature-owned change. Do not modify gameplay, project settings, autoloads, or renderer settings as part of visual asset preparation.

## 5. Completion checks

An asset is ready only when the file opens with the intended dimensions, aspect ratio, format, and alpha; crop, pivot, baseline, frame order, and padding match related assets; naming and location follow project conventions; Godot imports it without a missing-resource error; the selected node or material displays it at intended scale; it remains legible in a representative scene; and provenance or manual setup is recorded.

Report the files created, the scene or node changed, the checks actually run, and anything that still requires a manual editor step. Do not claim visual verification without inspecting a rendered result.
