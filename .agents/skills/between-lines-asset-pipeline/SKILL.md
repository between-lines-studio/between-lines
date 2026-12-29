---
name: between-lines-asset-pipeline
description: "Create, prepare, import, organize, and review visual assets for BETWEEN LINES while preserving Godot project conventions and a consistent art style."
---

# BETWEEN LINES — Asset Pipeline

## Workflow references

- [Asset production](references/asset-production.md) covers the request brief, creation method, export preparation, ownership, variations, and completion checks.
- [Godot integration](references/godot-integration.md) covers Godot 4.7 imports, node selection, SpriteFrames, reusable scenes, materials, and preview validation.

Use this self-contained skill whenever producing, converting, importing, replacing, or validating visual assets for BETWEEN LINES. Its style requirements capture the look shown in the ZIP supplied for this skill's creation: warm storybook office scenes, chibi 3D toon characters, tactile office props, and dark, cream, and gold interface surfaces.

## Before production

- Inspect the existing project files and asset conventions. Keep feature-owned assets with their feature; put genuinely reused media in shared asset locations.
- Identify intended use, target platform, display size, camera distance, transparency needs, animation needs, source/reference, license/provenance, and output format before choosing a pipeline.
- Prefer supplied project fonts, palettes, textures, and editable source files. Do not introduce tools, plugins, fonts, or runtime dependencies without need.
- Keep source artwork when it is useful for later editing; keep generated exports and source clearly named and organized. Never add `.godot/`, temporary renders, or unrelated build output.

## Format and import decisions

Choose formats based on actual use: PNG for raster transparency and UI sprites; SVG for simple scalable vector marks when the Godot import path supports the intended use; JPG/WebP for opaque artwork only when quality and engine support fit; image textures, font sources, and 3D formats according to existing project practice. Do not convert merely to chase a smaller file if it harms fidelity or editability.

Use descriptive lowercase `snake_case` names, stable names for referenced assets, and a feature prefix only when it helps avoid ambiguity. Keep sprites and atlas regions padded enough to avoid filtering bleed. For UI and pixel-aligned elements, check filtering, stretch, and mipmap behavior at intended sizes. For 3D textures, check tiling, texel density, compression artifacts, and lighting response in the real scene.

Let Godot create import metadata when it imports a file. Avoid hand-editing generated `.import` data unless the task specifically requires a setting change and the reason is documented. Do not change project-wide settings casually.

## Shader resources

When a visual result benefits from a shader, inspect the supplied project shaders and their use before creating a new one. The established examples cover spatial soft contact shadows and warm light pools, a canvas-item intro grade, and 2D or window-surface skies with cloud layers, city silhouettes, parallax, and weather. Preserve those distinct purposes; do not treat every example as a general-purpose filter.

Use Godot 4 `.gdshader` resources and attach them through the owning material/resource convention already used by the feature. Keep genuinely shared effects in shared assets; keep scene-specific effects with their owning feature. Expose only useful, bounded parameters with defaults that look correct in the neutral state. Prefer a texture, material setting, or geometry change over shader code when it is clearer and easier to maintain. Avoid editing project renderer settings to accommodate a new effect unless explicitly requested.

Check shader compilation/import and inspect the rendered result in context. Review normal and maximum effect values, bright and dim lighting, text and silhouette readability, edge aliasing/banding, and whether animated time-based effects remain calm. Keep effects inexpensive and avoid per-object full-screen passes. Do not claim a shader was visually verified unless a rendered result was inspected.

## Quality and review

- Review the original and exported asset at native size and intended in-game scale.
- Verify transparency edges, crop, color shifts, texture seams, font readability, animation bounds, and naming/path references as applicable.
- Compare against the closest project reference and existing neighbors. Check consistency of palette, line/edge weight, material finish, lighting direction, scale, and detail density.
- Place assets in a representative scene/mockup when that is possible without adding gameplay code. Inspect both close and gameplay camera views for clipping, readability, aliasing, collisions, and visual clutter.
- Keep a concise provenance note for external or generated sources, including the source/license when known. Do not use assets whose usage rights are unclear for shipped content.
- Do not report visual verification unless the rendered result was actually inspected. Do not run tests unless requested; asset import or screenshot review can be reported separately from tests.

## Scope boundaries

This skill covers media production and Godot asset integration, not gameplay or application behavior. Do not create autoloads or new runtime dependencies for an asset task. A scene or script change is allowed when the user requests integration, but keep it feature-owned and minimal. Do not overwrite user-edited files or replace a referenced asset without checking its existing role.
