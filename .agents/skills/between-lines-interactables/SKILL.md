---
name: between-lines-interactables
description: "Create and adapt readable interactive-object assets for BETWEEN LINES, including office stations, code-learning props, controls, boards, and their visual states."
---

# BETWEEN LINES — Interactive Object Assets

For actual export, import, scene setup, and preview, also read `between-lines-asset-pipeline/references/asset-production.md` and `between-lines-asset-pipeline/references/godot-integration.md`.

Use this skill to design or create in-world objects that invite, explain, or display an action in BETWEEN LINES. The visual rules and examples here were distilled from the supplied game archive: its office gameplay captures and the object designs for variable stands, decision gates, the RUN console, elevator buttons, boards, and task stations. The instructions below are self-contained; they do not require that archive to be present later.

## Core design goal

Make each object read as a real ByteWorks office object and as a clear part of the code-reading lesson. A player should understand what to inspect or use from its silhouette, placement, label, and state. The office is the program: a value belongs on a stand, a decision is a physical gate with two lanes, a run begins at the dispatch console, and a step can leave a numbered paper marker behind.

Create an asset that supports the object's established purpose. Do not invent controls, puzzle rules, rewards, or object behavior from appearance alone. If the intended action is unknown, create a neutral visual asset and leave its affordance uncommitted.

## Object families

- **Value/variable stand:** a small cardboard easel or stand carrying a variable name and a paper slip for its current value. Keep the name and value on separate, clearly ordered surfaces. A changed value should be readable at gameplay distance.
- **Decision gate:** a physical checkpoint with distinct YES and NO routes. Make both lanes equally visible before a choice; show the chosen route with a clear path, marker, or state change. Do not make a correct route look more attractive before the player decides.
- **RUN/dispatch console:** a sturdy dark-edged pedestal with one large, unmistakable red push button and a short RUN label. Keep the button face clear and visually separate from supporting panels.
- **Queue rail and task cards:** use a strong horizontal rail, repeatable numbered clips, and upright paper cards. Active, held, completed, and empty slots should be distinguishable by marker/shape as well as color.
- **Code, variable, and evidence boards:** use a dark chalk/green work surface with a wood or kraft frame, large readable headings, and a restrained number of slips or values. Keep evidence and action targets visually distinct.
- **Office task stations:** build from the task's actual workplace meaning: printer, mail shelf, returns cart, elevator panel, projector cart, desk, or supply cabinet. Use only details that communicate the station's role or support its established interaction.

These families describe the supplied game's visual vocabulary, not a requirement to place every object in every scene.

## Shared visual construction

The archive's objects are handmade office pieces built largely from cardboard, paper, wood, and a few metal or brass details. Use chunky, low-poly forms with softened corners, visible dark-brown outlines, a kraft cut edge, matte surfaces, and soft grounded shadows. Keep surfaces clean and lightly worn; avoid photorealism, shiny plastic, thin technical sci-fi parts, random clutter, and tiny decoration that vanishes from the game camera.

Use these archive-derived color anchors where they suit the object:

- Kraft body `#B98A52`; darker kraft `#8E6438`; wood/ink trim `#5A3A22`.
- Warm paper `#F4ECD8`; bright paper/highlight `#F5C842`.
- Positive/YES `#4FAE62`; negative/NO `#D0564B`.
- Brushed brass for elevator and floor-directory hardware: `#C9A24A`, dark brass `#8A6A2C`, pale brass `#F0D488`, engraved text `#4A3412`.

Use color with a label, icon, position, or shape cue. For written labels, use the game's familiar rounded office lettering; for code and values, use a clear monospaced face. Preserve generous label areas and use real supplied text only. Do not put illegible pseudo-writing on small props.

## Interaction states

Create only the states needed by the object's real use. Keep one stable base mesh/silhouette and change a small set of materials, lights, labels, or overlays:

- **Available/idle:** clear base materials and an obvious action surface; no constant pulsing.
- **Focused/approached:** a modest tape/brass outline, slight lift, or brighter label that remains distinct from the idle state.
- **Pressed/selected:** show physical depression, an inset/lit button, or a clear selected marker.
- **In use:** show the current value, route, card, or task evidence where that is part of the object's established role.
- **Complete/approved:** use a green mark, check shape, or completed paper state, not green alone.
- **Blocked/locked/soon:** mute the active face, keep the object's purpose recognizable, and use a short label or lock/closed shape when the state is part of the game.
- **Error/rejected:** use a red mark and a distinct cross/bar/position change; keep it calm and readable rather than punitive.

States should remain legible without animation. Use a short, restrained pulse only to direct attention to a required action. Avoid blinking, continuous glow, or making every object animate at once.

## Shader treatment

Shaders may add a soft warm highlight to a focused object, a restrained pressed/in-use light to a real button or display, or a matte paper/cardboard surface variation that remains quiet. Keep shader feedback secondary to the physical state: the silhouette, label, icon, selected marker, or value must still explain the state with the effect disabled. Do not add glow to every available object, animate idle props for attention, or let a shader reduce text contrast. Match world lighting and shadow direction; use the project's soft-shadow and warm-light-pool language where appropriate instead of hard fake outlines or bright neon rims. Keep the idle material attractive and complete on its own.

## Scale and composition

Design for the actual gameplay camera and target resolution. Faces, values, step numbers, and button labels must read from the normal play view; check the object beside a character and the UI that explains it. Keep approach surfaces and hand/character clearance visible. For board/stand variants, reuse established dimensions and layout from the corresponding in-game object rather than normalizing every prop to one size. In the supplied variable-easel design, the board is about 1.05 × 1.15 m and the value slip sits around 1.62 m high; in the gate design, a lane is about 1 m wide with substantial posts. Treat these as references for those object types, not universal dimensions.

Put feature-owned object media with its owning feature under `features/world/assets/objects/`; object scenes belong with the feature's scenes. Use shared locations only when multiple features genuinely reuse an asset. Preserve existing filenames and resource paths when replacing an asset.

## Creation and review

1. Identify the object's purpose, intended action, owning feature, camera distance, output format, and required states.
2. Inspect the existing object and its use before changing its silhouette or labeling.
3. Create the neutral silhouette and material blockout first; confirm that the object is recognizable without text.
4. Add its functional face, labels, numbered evidence, and only the state variants the game needs.
5. Review at normal gameplay scale and next to a character/UI panel. Check silhouette, text/value readability, state clarity, contrast, shadows, clipping, and visual clutter.
6. Export and integrate the asset into the owning scene with the correct 2D or 3D node/material workflow, then preview it at gameplay scale.
7. Report the asset files and states created, the scene or node setup, and which visual checks were actually performed.

This skill governs asset design and object presentation. Do not add GDScript, signals, input handling, collision, navigation, or new gameplay rules unless implementation behavior is separately requested. Do not modify global rendering settings to force an asset look.
