# Paper-doll pipeline

This page sets the shared format and workflow for every BETWEEN LINES character. Characters are layered cardboard cards like the Operations Manager and Pip (see "3D characters"): each body part is a solid kraft-walled card slab carrying the SVG front and back art, with raised cardboard sub-layers. Every character uses the same armature, bone names and clips as the Operations Manager, so one Godot animation setup drives the whole cast.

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
| 3. Build the character as a layered card like the OM from the SVG art, with the OM's limb depths and centred arms, skinned to the shared armature with the layered-card `walk` and `idle` (see "3D characters" and its proportion rule) | blender-technical-artist | `<source>/<id>.blend` |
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
- **Layered-card walk (OM and Pip):** a calm office gait. Legs swing on rotation X about each leg slab's own mid-depth (about ±23°, rolling continuously over the sole so heel-to-toe hand-over has no jump, heel strike to push-off, eased swing with no overshoot so contacts linger), the stance foot stays planted at its rest height, the swing foot clears by about 1.8 cm, the body bobs about 1.5 cm (lowest at contact), arms swing about +12°/−8° a little behind the legs about a pivot inside their own slab, the head nods under 1°, and there is no body twist or roll. Stride is 0.28 m per step (upper-body bob 1.5 cm while the legs stay planted). The feet are planted when `walk_animation_speed` = `walk_speed` / (0.56 × instance scale): 2.07 for the player at 1.55 m/s and scale 1.34, 1.96 at 1.1 m/s and scale 1, 1.07 at 0.6 m/s and scale 1.
- **Samplers:** animated channels are LINEAR, keyed every frame; constant channels may export as 2-key STEP. Flat cards that keep the old 8-pose clip stay STEP.
- **Facing:** the front faces glTF +Z, which is Godot's model front.

## Godot import

On first import, Godot sets each new character's `.glb.import` to extract textures (`gltf/embedded_image_handling=1`), which dumps about 25 PNGs next to the `.glb`. Set it to `3` instead (embed, as in `operations_manager.glb.import`) and delete any extracted PNGs, so every character keeps its textures inside its `.glb`.

In game, each character is a scene whose root uses the `PaperDollWalker` script (`core/scripts/core/paper_doll_walker.gd`), with the `.glb` instanced as a child named `Visual`:
- the player is `features/player/scenes/player/operations_manager.tscn`;
- coworkers are `features/world/scenes/npcs/<id>.tscn`, using `OfficeCoworker`.

The `walk` and `idle` clip names are part of that contract.

## 3D characters

**Sides in the game:** Godot repaints every character's kraft sides at load (`core/scripts/core/cardboard_paint.gd`): each side takes the fill colour just inside the ink outline and is lit as if rounded. Keep building kraft walls as described below, in one material ending in `_edge`; name the drawings `..._art_front` / `..._art_back` and keep the outline ink at #4A2A14, because the painter finds them that way.

Every character is a layered cardboard card built in Blender, the same as the Operations Manager and Pip: a mix of 2D art and real depth that still reads as cardboard. Two other looks were tried and rejected: a single thick card (still read as 2D) and a smooth full 3D toon model (lost the cardboard look). The SVG front and back are the design reference and also the art printed on the slab faces.

The Operations Manager (`operations_manager`) is the reference layered card, carrying the original art, rig and smooth walk. The slabs are nested in depth around the centre line (joints unchanged). Blender Y, front is −Y: head slab −0.050 to +0.060 (about 0.145 m deep with its layers, set back over the torso as far as the collar allows, one solid kraft-walled block), arms 0.068 m deep and centred in the torso depth (arm_r −0.034 to +0.034, arm_l −0.036 to +0.032), so they come out of the torso's sides like shoulders and need no shoulder tabs, body −0.054 to +0.054, legs 0.088 m thick (leg_r −0.042 to +0.046, leg_l −0.046 to +0.042) and lifted so both soles rest at z 0, inside the body depth so the leg swing stays hidden under the belt. Depth centres: head about 0 cm and torso 3.5 cm in front of the legs. Each slab's front and back carry raised kraft-walled sub-layers, UV'd into the slab's own art texture, 0.015 m per step except on the head: front face 0.01 m, hair and eyes 0.02 m, hands and shoes +1; back face rim 0.005 m, hair and collar 0.01 m, crown (hair inset 9 px) 0.015 m, shirt back panel 0.015 m, belt band 0.03 m, hands and shoes +1. The body front is set by depth instead: collar points and tie knot 0.004 m (flat so the set-back chin stays in front), badge 0.0125 m, belt band 0.028 m, tie blade and buckle 0.042 m, at least 5 mm behind the arms. The Director (`director`) is a layered card built the same way from its own art, with the OM's slab depths (head -0.05 to 0.06, body -0.054 to 0.054, arms and legs as the OM). It has no belt, so its leg slabs stop at z 0.37 and their fronts slant back above z 0.24 (to 12 mm in front of mid-depth), keeping the leg tops behind the jacket front through the walk. On 2026-12-25 the OM build was brought to the same finish as Pip (art, depths, rig and timing unchanged): paper grain baked into every art and backing image and a tileable kraft edge texture with ply lines, arms cut along the shirt side edges and capped in kraft, leg tops trimmed at z 0.37, slab walls on the art plane with backings 0.6 mm behind (no side seam), kraft fills under the bases of raised layers that overhang their slab, and materials named `mat_<id>_<part>_{front,back}_{art,backing}` plus `mat_<id>_edge` (so `CardboardThickness` suffix matching no longer applies to layered cards, which are too deep to be thickened anyway). Pip (`pip`) was redrawn from scratch and rebuilt on 2026-12-25 (user request) as a layered card on the OM template: the OM head, face (eye width / head width 0.21), body, limbs and slab depths, with a flat-topped guide cap (crown, slate band, short brim, badge disc with its ring as one layer) and a clipboard in the left hand inside `arm_l`. It has the same finish as the OM, kraft layer-base fills included. Its arms are cut along the shirt side edges and capped in kraft so the sleeve tops never cross the shirt front in the walk, its leg slabs stop at z 0.37 like the Director, and its back collar layer is only the band below the head. Paper grain is baked into its art and backing images and its edge uses a tileable kraft texture (the OM and Director are flat colour). It is 1.21 m tall (the cap crown), and its walk plants at `walk_animation_speed` 1.05 at `walk_speed` 0.6, as the Director. Hana (`hana`) had her art reworked and was rebuilt on 2026-12-26 (user request) as a layered card with the OM's slab depths, Pip's finish (paper grain, kraft edge texture, layer-base fills) and the Director's slanted leg fronts. Her blouse and lapels stay within 0.004 m so the chin stays in front; the pocket flaps, buttons and hem stand 0.012-0.018 m, the back panel and back collar 0.015 m, and the bun is a deep block. She is 1.25 m tall (the bun). Every other character is still a flat card until it is converted.

**Proportion rule for every layered card (new and converted characters, as the OM and Pip):**

- The head is a solid block about as deep as the torso (about 0.11 m), not a thin card, set back over the torso only as far as keeps its face layers in front of the shirt and collar layers; further back and the collar covers the chin.
- Limbs are proportionally thick to the head and torso: arms about 0.068 m deep and legs about 0.088 m deep (head about 0.11 m, torso about 0.11 m).
- Arms sit centred in the torso depth, not in front of the chest. From the side they line up with the body and swing inside its depth. From the front, the sleeve part that crosses the torso hides behind the shirt, so chest details such as a badge stay visible.
- No shoulder tabs: a centred arm already overlaps the torso.
- Legs sit inside the torso depth, so the tops of the legs stay hidden under the belt or hem through the whole walk.

- **Style:** keep the SVG art, proportions and dimensions; do not remodel the character. Each part (head, body, arm_r, arm_l, leg_r, leg_l) is a solid card slab with the art on its front and back faces and kraft walls round its silhouette.
- **Layers:** raised sub-layers cut from the SVG shapes (face, hair, eyes, collar, tie, belt, badge, hands, shoes and similar), each with kraft walls and UV'd into its slab's own art texture, at about 0.015 m per step. Layers under the chin stay shallow (about 0.004–0.012 m) so the face stays in front of them; larger details below the chin (tie blade, buckle) may stand up to about 0.042 m but stay at least 5 mm behind the arms.
- **Depth:** follow the proportion rule above: head and torso about 0.11 m, arms about 0.068 m centred in the torso, legs about 0.088 m inside the torso, both soles at z 0.
- **Mesh and skinning:** one skinned mesh `<id>_cutout`. Each slab and its layers is weighted 1.0 to one bone: head (hair, hat, face) → `head`; torso, collar, tie, badge and belt → `body`; arm and hand → `arm_r` / `arm_l` (the character's own right is image-left from the front); leg and shoe → `leg_r` / `leg_l`.
- **Rig and clips:** the shared armature, bone names and hierarchy, with the layered-card walk and idle under "Rig and animations".
- **Materials:** `mat_<id>_<part>_art_front` / `mat_<id>_<part>_art_back` for the printed faces and `mat_<id>_edge` for every kraft wall. `CardboardThickness` leaves the character alone because it is already modelled deeper than 0.05 m.
- **Origin and facing:** origin at the base centre, front toward glTF +Z. Keep the shared contact shadow object.
- **Export:** headless (`-b`), with exactly `bpy.ops.export_scene.gltf(export_format='GLB', export_animation_mode='NLA_TRACKS', export_anim_slide_to_zero=True, export_sampling_interpolation_fallback='LINEAR', export_cameras=False, export_lights=False)`. Without slide-to-zero the poses shift by one frame. The fallback must be LINEAR for the smooth walk: with `'STEP'` the per-frame keys export as STEP and the walk snaps. Flat cards still on the 8-pose stop-motion clip export with `'STEP'`.
- **Godot:** layered cards set `turn_to_heading` on `PaperDollWalker` so they face their walking direction, as the OM and Pip scenes do. Flat cards keep the 24° side turn.
- **Checks before export:** the walk self-check passes (soles planted, no sliding); on every walk frame no leg vertex sits in front of the torso front above the hem (a character without a belt band needs its leg tops trimmed and set back, as the Director); in a side render the head, arms and legs line up with the torso and nothing pokes out in front of the face or chest; in the front and back renders the chin sits in front of the collar and the chest details stay visible.
- **Previews:** front, back, side, ±40°, back three-quarter, the 8 walk poses, idle, and a high 35° game view, in a temporary folder outside the repository.

### Flat characters (fallback)

Until it is converted, a flat character gets runtime depth from `CardboardThickness` (`core/scripts/core/cardboard_thickness.gd`), which `PaperDollWalker` applies to the `.glb` cutout and `CoworkerRig` to mix-and-match coworkers. It moves the front and back drawings 0.1 m apart and fills the gap with each side's silhouettes in kraft `#9C7142` (`cardboard_edge.gdshader`), and it skips any cutout already modelled at least 0.05 m deep. This is a stopgap only: convert characters to layered cards rather than adding card depth. The modelled 0.1 m card (half-slabs, back alignment, `mat_<id>_edge`) is superseded and is not built any more.
