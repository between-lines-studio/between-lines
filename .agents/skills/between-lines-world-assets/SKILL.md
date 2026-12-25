---
name: between-lines-world-assets
description: "Create or adapt BETWEEN LINES office environments, characters, furniture, props, and environmental visual storytelling consistent with the project's reference game."
---

# BETWEEN LINES — World Assets

For production, export, and Godot integration, also read `between-lines-asset-pipeline/references/asset-production.md` and `between-lines-asset-pipeline/references/godot-integration.md`.

Use this self-contained skill for office environment art, environmental set dressing, characters, furniture, readable props, and visual variations of existing world assets. Its visual specifics were derived from the gameplay screenshots and overview images in the ZIP supplied for this skill's creation. This skill covers visual production and placement only.

## Reference and ownership

Inspect the current world and player assets before creating anything. Preserve their established layout, model scale, camera, and character identity. The supplied artwork depicts a compact, warmly lit office with tiled floors, timber trim, desks, storage, plants, task stations, small stylized staff, a persistent work panel, and clearly staged task feedback. The promotional poster is a mood treatment, not a literal office layout.

Store assets with their owning project feature; only broadly reused materials belong in shared asset locations. Follow the project's actual model, texture, and naming conventions. Do not relocate existing referenced resources just to make a preferred folder structure.

## Environment language

Build a friendly, compact workplace from readable blocks and repeated modules: warm timber framing and desks, terracotta or honey tile, dark wood trim, cream paper/signage, muted brass details, potted plants, filing/supply furniture, windows, and pools of warm light. Preserve navigable open routes and a clear focal work area. Dense staging is appropriate only where it helps the player read the office as lived-in; never hide interactable targets behind decoration.

Use low-poly/storybook forms with clear silhouettes and controlled bevels. Materials should read at a glance: matte painted walls, warm wood, ceramic/glass highlights, soft paper, modest metal hardware. Use broad, warm key lighting and soft shadows; brighter task areas should guide attention while corners can fall darker. Avoid photorealistic grime, high-frequency clutter, random prop scattering, and a uniformly dark or uniformly saturated scene.

## Shader use in the office

Use shaders to reinforce room materials, time, and lighting. The project reference includes soft contact shadows for characters, broad oval warm-light pools, and layered window/sky treatments for clouds, city silhouettes, parallax, and restrained weather. Match the shader to the physical source: lamp pools belong on floors near lamps, window skies stay framed by real window geometry, and contact shadows stay close to feet or object bases. Keep ordinary walls, floors, and furniture matte and visually stable.

Do not use a full-scene grade as the default look for everyday rooms; reserve dramatic grading for a specifically established intro or story treatment. Keep weather and parallax subtle enough that windows still read as windows and never imply exterior movement that conflicts with the room. Avoid procedural noise that resembles dirt, strong bloom, hard-edged fake shadows, and effects that obscure routes or interactable silhouettes. Check shaders with the actual room lighting and camera, including bright and dim scenes.

## Characters and props

Keep characters approachable and consistent with the game's chibi layered-cardboard language (like the OM and Pip): large readable head/face, simple body/clothing shapes, warm skin tones, distinctive hair/accessories, and clean front/side/back readability at intended camera distances. Preserve established characters' silhouettes and identity; inspect the source before making variants. Facial and clothing detail must not disappear at gameplay scale.

Props should explain their office role through shape, placement, and a small number of details: desks hold work surfaces and office items; cabinets read as storage; signage names its destination; code concepts can appear as physical office evidence. Keep functional-looking objects consistent with the established interaction model, but do not imply new controls or mechanics in prop art alone.

## Scale, composition, and placement

Use measured values from the active world scene as the baseline. Preserve camera framing, floor grid/perspective, relative heights, door and furniture clearances, and sight lines to the player's current objective. Repeat established materials and dimensions when adding adjacent furniture. Maintain sufficient value contrast between object and backdrop so silhouettes remain visible in the follow camera and overview.

For environmental variants, change only the relevant story cue (lighting, a small prop group, or room dressing) while retaining the office's core material and architectural language. Distinguish a new learning concept with one clear focal prop or sign; do not restyle the full environment for every concept.

## Validation checklist

1. Inspect the owning scene and closest existing asset before editing.
2. Check asset scale, origin/pivot, facing, collision footprint if applicable, and material slots against surrounding objects.
3. Review the asset in the follow camera and overview at gameplay scale. Ensure paths, doorways, card stations, characters, and task objects remain visible and reachable.
4. Inspect warm and dim lighting states if the asset appears in both; maintain readable silhouettes and avoid blown highlights.
5. Confirm the result matches the established palette, geometry, texture density, and light direction. Capture/inspect rendered screenshots when the project workflow permits.
6. Export and integrate the asset using the owning scene's established mesh, material, texture, or 2D cutout workflow.
7. Report file paths, important placement/material choices, the scene changes, and any checks actually performed.

Do not create GDScript, alter navigation/gameplay logic, or change global rendering settings for a world-art task unless the user explicitly requests that separate implementation work.
