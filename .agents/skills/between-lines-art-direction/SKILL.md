---
name: between-lines-art-direction
description: "Keep new or recreated BETWEEN LINES art, environments, characters, and interfaces consistent with the project's visual references. Use before visual asset or style work."
---

# BETWEEN LINES — Art Direction

Use this self-contained skill for any visual creation or adaptation for BETWEEN LINES. Its specifications were distilled from the gameplay captures, overview artwork, poster, and concept images in the ZIP supplied for this skill's creation. Apply the written specifications below directly; using the ZIP again is not required.

## Visual identity

Between Lines is a warm, storybook office where code is made tangible through office work. The dominant scene style is a compact, readable, low-poly 3D office with simplified geometry, warm wood, terracotta and honey floors, dark walnut trim, cream paper, and soft amber light. Characters are friendly small paper-doll/chibi figures with clear silhouettes, expressive faces, simple clothing, and restrained outlines. Keep props recognizable at gameplay camera distance; use purposeful wear and handcrafted details sparingly.

The interface is a legible office workstation layered over the world: dark brown panels, cream text and paper, muted tan controls, teal information/action controls, and yellow tape highlights. It should feel tactile and administrative, not like a generic sci-fi HUD. UI and world share warm materials, dark ink outlines, soft down-right shadows, and compact rounded forms, while maintaining contrast and clear separation.

Promotional/title art may use deep indigo night, glowing golden paths, a large dimensional gold title, and code concepts as architecture. Keep this dramatic treatment confined to promotional or title art. Everyday office scenes stay warm and grounded.

## Shader direction

Use shaders as a restrained extension of the established materials and lighting. The supplied project examples use soft contact shadows for paper-doll characters, broad warm lamp pools, a shared intro grade, and layered sky/window views with clouds, weather, city lights, and parallax. Preserve these roles: ambient world shaders establish time/weather, soft shadows ground cutouts and props, and the intro grade is a scene-level treatment rather than a default filter for every screen.

Keep normal office materials matte and readable. Shader color, grain, dither, outlines, or glow must support the kraft, paper, wood, ink, and brass palette rather than wash it out. Avoid strong distortion, noisy animated textures, conspicuous scanlines, neon rims, or effects that compete with faces, labels, code, or interaction states. Prefer a static material or authored texture when it gives the same result more simply. Animated effects should be subtle, purposeful, and stable at the intended camera distance.

## Consistency checks

- Match camera, scale, lighting, edge treatment, palette, and detail density to the intended in-game use.
- Establish a small palette and material set for each asset family and reuse it across related assets.
- Use Fredoka for display, Nunito for readable interface/body text, and JetBrains Mono for code where those bundled project fonts are available. Do not substitute novelty fonts.
- Give every accent a role: yellow marks attention/code flow, red marks run/error/rejection, green marks success/approval, teal marks informational action. Never rely on color alone for meaning.
- Keep paper, wood, cloth, plastic, and metal distinct through value, roughness, shape, and restrained texture. Avoid noisy grunge, glossy plastic, photorealism, neon, thin high-frequency detail, and unrelated decorative motifs.
- Preserve established names, character identity, object function, and world layout. Do not invent lore or imply a gameplay mechanic unsupported by the repository.
- Prefer original work guided by the references. Do not trace/copy a third-party game's art, assets, logo, or exact composition.

## Working method

1. Identify the asset family, in-game use, target resolution, and viewing distance.
2. Inspect existing assets before proposing a new style or format.
3. State a short visual brief: silhouette, materials, palette, lighting, scale, and any variants/states.
4. Create the smallest useful asset set and keep variants visually related.
5. Review it in its intended game context and at actual display size. Check silhouette, legibility, contrast, crop, and consistency with neighboring assets.
6. Report files created, visual checks performed, and unresolved assumptions.

Do not create GDScript as part of art direction or asset work unless the user separately requests implementation code. Do not modify project settings as a way to force an asset style.
