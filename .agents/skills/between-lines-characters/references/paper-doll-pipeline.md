# Paper-doll pipeline

This page sets the shared format and workflow for every BETWEEN LINES character. Characters are real 3D toon models (see "3D characters"); the SVG front and back are the design reference. Every character uses the same armature, bone names and stop-motion clips as the Operations Manager, so one Godot animation setup drives the whole cast.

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
| 3. Model the character in 3D from the SVG reference, skinned to the shared armature with the 3D `walk` and `idle` (see "3D characters") | blender-technical-artist | `<source>/<id>.blend` |
| 4. Export | blender-technical-artist | `.glb` at the path in `characters.json` |
| 5. Preview: front, back, side, ±40° and back three-quarter stills, the 8 walk poses, idle, and a high 35° game view | blender-technical-artist | Renders in a temporary folder outside the repository, not kept |
| 6. Review | asset-reviewer | pass or fail for each checklist item |

Build notes:
- The repository holds no Python scripts, so the build is done in Blender itself.
- The finished `.blend` files are the only source for the rig and animations. Don't delete them, and keep their textures packed inside. Start a 3D character from `pip.blend`, not from a flat card.
- Export one character at a time with headless Blender (`-b`). Blender 5.3 crashed when exporting this rig from an open interactive session.
- The existing `export_report.json` and `pieces/parts.json` files were written by the scripts that first built the cast. They are records only, and this workflow doesn't update them.

## Piece format

The SVGs are the design reference for the 3D build (palette, silhouette, identity), not its textures. Flat characters not yet converted still use them as their cutout art.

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
- **3D joints:** shoulders at x ±0.17, z 0.645–0.665; hips at x ±0.07, z 0.36, symmetric. Flat cards keep the piece-format joints above.
- **glTF animations:**
  - `walk`: a smooth 1.0 s two-step loop, keyed every frame at 24 fps (layered cards and 3D);
  - `idle`: a smooth 2.0 s breathing loop (soft body bob, slight arm and head drift).
- **3D walk poses:** legs and arms swing forward and back on rotation X (legs about ±0.36–0.40 rad, arms about ±0.42 rad, opposite to the legs), the swinging leg lifts slightly, and the feet stay grounded. The flat cards' walk swings limbs sideways in the card plane; that suits flat cards only.
- **Layered-card walk (OM, and Pip once rebuilt):** a calm office gait. Legs swing on rotation X about each leg slab's own mid-depth (about ±18°, heel strike to push-off, eased swing with no overshoot so contacts linger), the stance foot stays planted at its rest height, the swing foot clears by about 1.8 cm, the body bobs about 1.5 cm (lowest at contact), arms swing about +12°/−8° a little behind the legs about a pivot inside their own slab, the head nods under 1°, and there is no body twist or roll. Stride is 0.20 m per step (upper-body bob 1.5 cm while the legs stay planted). The feet are planted when `walk_animation_speed` = `walk_speed` / (0.40 × instance scale): 2.89 for the player at 1.55 m/s and scale 1.34, 2.75 at 1.1 m/s and scale 1, 1.5 at 0.6 m/s and scale 1.
- **Samplers:** animated channels are LINEAR, keyed every frame; constant channels may export as 2-key STEP. Flat cards that keep the old 8-pose clip stay STEP.
- **Facing:** the front faces glTF +Z, which is Godot's model front.

## Godot import

On first import, Godot sets each new character's `.glb.import` to extract textures (`gltf/embedded_image_handling=1`), which dumps about 25 PNGs next to the `.glb`. Set it to `3` instead (embed, as in `operations_manager.glb.import`) and delete any extracted PNGs, so every character keeps its textures inside its `.glb`.

In game, each character is a scene whose root uses the `PaperDollWalker` script (`core/scripts/core/paper_doll_walker.gd`), with the `.glb` instanced as a child named `Visual`:
- the player is `features/player/scenes/player/operations_manager.tscn`;
- coworkers are `features/world/scenes/npcs/<id>.tscn`, using `OfficeCoworker`.

The `walk` and `idle` clip names are part of that contract.

## 3D characters

Every character is a real 3D toon model built in Blender, like an ordinary 3D game character. A thick card was tried and rejected because it still read as 2D. The SVG front and back are the design reference for palette and identity, not textures.

No character is a full 3D toon any more. The Operations Manager (`operations_manager`) is a layered card: six 0.035 m kraft-edged card slabs (legs at about -0.02 m, body 0, arms and head about +0.03 m) carrying the original art, rig and card walk, with `turn_to_heading` off. The slabs are nested in depth around the centre line (joints unchanged). Blender Y, front is −Y: head slab −0.063 to −0.003 (about 0.095 m deep with its layers, one solid kraft-walled block; from behind the body covers the collar), arms −0.129/−0.132 to −0.093/−0.096 (in front of the body only, so their back swing clears the tie and belt by at least 3 mm), body −0.047 to +0.047, legs 0.05 m thick at about −0.025 to +0.025, inside the body depth so the leg swing stays hidden under the belt. Head and torso depth centres sit about 3.5 cm in front of the legs: the chin must stay in front of the tie and collar. Each slab's front and back carry raised kraft-walled sub-layers, UV'd into the slab's own art texture, 0.015 m per step except on the head: front face 0.01 m, hair and eyes 0.02 m, hands and shoes +1; back face rim 0.005 m, hair and collar 0.01 m, crown (hair inset 9 px) 0.015 m, shirt back panel 0.015 m, belt band 0.03 m, hands and shoes +1. The body front is set by depth instead: collar points, tie knot and badge 0.0125 m, belt band 0.028 m, tie blade and buckle 0.042 m, at least 5 mm behind the arms. Pip (`pip`) is a layered card built the same way, with the OM's proportions and the shared smooth walk (`turn_to_heading` on). Its slabs (front, back Y) are head -0.05 to 0.01 (one solid block), arms about -0.13 to -0.095, body -0.047 to 0.047 and legs 0.05 thick inside it. The head layers, cap included, keep the head about 0.10 m deep: front face 0.01 m, fringe and eye whites 0.02 m, pupils and cap crown 0.025 m, cap brim 0.032 m; back rim 0.005 m, hair 0.01 m, cap crown 0.015 m, cap button 0.022 m, and a neckerchief knot 0.051 m that clears the shirt back. Body: neckerchief (below the chin) 0.025 m and badge 0.02 m on the front, shirt yoke 0.008 m and hem band 0.015 m on the back. Shoes 0.02 m front and back, trousers below the hem 0.01 m on the back, hands 0.015 m. Its walk plants at `walk_animation_speed` = `walk_speed` / 0.40 (1.5 at 0.6). Every other character is still a flat card until it is converted.

- **Style:** stylised chibi toon. The head is about 1/3 of the height and the figure is about 1.17–1.2 m tall. Flat colours from the character's SVG palette, smooth-shaded rounded forms, low to mid poly (target about 15k triangles or fewer).
- **Outline:** ink `#4A2A14` as an inverted hull: a Solidify modifier with flipped normals, applied into real geometry, using `mat_<id>_outline` with backface culling. Small face details (eyes, pupils, highlights, blush, mouth, badges) have no outline.
- **Face:** modelled as shallow geometry on the head: eye whites, pupils, highlight dots, brows if the art has them, smile and blush.
- **Mesh and skinning:** one skinned mesh `<id>_model`. Every part is weighted 1.0 to one bone: head, hair, hat and face → `head`; torso, tie, badge and belt → `body`; arm and hand → `arm_r` / `arm_l` (the character's own right is image-left from the front); leg and shoe → `leg_r` / `leg_l`.
- **Rig and clips:** the shared armature, bone names and hierarchy, with the 3D joints and walk poses under "Rig and animations".
- **Materials:** `mat_<id>_<part>`, each with a tiny packed flat-colour texture so every material is textured. No material name may end in `_front` or `_back`, because `CardboardThickness` keys on those suffixes.
- **Origin and facing:** origin at the base centre, front toward glTF +Z. Keep the shared contact shadow object.
- **Export:** headless (`-b`), with exactly `bpy.ops.export_scene.gltf(export_format='GLB', export_animation_mode='NLA_TRACKS', export_anim_slide_to_zero=True, export_sampling_interpolation_fallback='LINEAR', export_cameras=False, export_lights=False)`. Without slide-to-zero the poses shift by one frame. The fallback must be LINEAR for the smooth walk: with `'STEP'` the per-frame keys export as STEP and the walk snaps. Flat cards still on the 8-pose stop-motion clip export with `'STEP'`.
- **Godot:** 3D characters set `turn_to_heading` on `PaperDollWalker` so they face their walking direction. Flat cards keep the 24° side turn.
- **Previews:** front, back, side, ±40°, back three-quarter, the 8 walk poses, idle, and a high 35° game view, in a temporary folder outside the repository.

### Flat characters (fallback)

Until it is converted, a flat character gets runtime depth from `CardboardThickness` (`core/scripts/core/cardboard_thickness.gd`), which `PaperDollWalker` applies to the `.glb` cutout and `CoworkerRig` to mix-and-match coworkers. It moves the front and back drawings 0.1 m apart and fills the gap with each side's silhouettes in kraft `#9C7142` (`cardboard_edge.gdshader`), and it skips any cutout already modelled at least 0.05 m deep. This is a stopgap only: convert characters to 3D rather than adding card depth. The modelled 0.1 m card (half-slabs, back alignment, `mat_<id>_edge`) is superseded and is not built any more.
