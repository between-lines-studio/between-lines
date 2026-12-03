# UI components

Use this catalogue to keep components consistent. Implement reusable helpers in the existing UI feature and compose them rather than styling each instance independently. Gameplay and world behavior remain owned by their corresponding features.

Shader effects are optional surface polish, never the source of component structure or state meaning. Preserve sharp text and icon layers above any material effect. If a shader marks focus, press, error, or completion, also retain the established border, glyph, label, or shape cue so the state is clear when motion is reduced or the effect is not visible.

## Sidebar and request memo

Sidebar order: title row → request label/title → Director's request → Work Queue code → status → flexible space → controls → hint. A request memo is a cream card with a small-caps label, concise request body, and optional “Peek at the code” disclosure. The default state is collapsed; expanded may show code; disable/dim during a run. The memo must state the request, never the hidden rule.

## Work Queue code card

Use a chalk surface with chalk border and chalk-readable code. Keep a pinned tape variables strip at the bottom. Highlight the current line with a translucent tape band and a 4 px left marker; mark errors with a red bar and warning glyph. Variable changes flash tape color for 0.3 s. Language selection changes displayed syntax only, never layout or runtime behavior.

## Task cards and rail

Cards have cream bodies, kind-colored headers, a clip circle, and readable face text. Hung cards face the room; nested cards hang lower. Held cards may sway gently. Active/error states retain a clear shape or border signal, not color alone. Break labels after underscores and `(` as needed; step down long labels without going below the tuned 3D minimum of 25 px. The rail uses numbered clips and a visible active-card marker.

## Status, divergence, and evidence

- TRUE/APPROVED use green plus text and check glyph; FALSE/REJECTED use red plus text and cross glyph.
- A divergence marker calls out the first differing card and a short factual outcome note, never the correction.
- Job logs use cream paper, punched-hole edge, monospace text, and a binder clip.
- Variable boards use a kraft backing with cream label strip; values read clearly at a glance.
- Replay controls are a compact physical-looking remote with Play, Pause, Restart.

## Speech and interaction prompts

Speech bubbles use cream, 2 px ink outline, a tail toward the speaker, max width 260 px, max 3 lines, and 14 px bold body. Interaction prompts use a dark pill, tape border, cream text, and name the action/object. Blocked actions during a run must have a distinct state and concise explanation.

## Menus and completion

Title uses a kraft box-lid motif and stamped title treatment. Completion uses a manila-folder treatment, approval stamp, one-line result, and next-request action. Pause uses a centered clipboard with Resume, Restart request, and Quit; dim the scene by 40%.

## Buttons and shared helpers

Minimum hit size is 40×40 px. Buttons use 9 px radius and Nunito bold: Run uses `stamp_red`, secondary uses `#6B5A45`, Next uses `stamp_green`, language toggle uses `info_blue`. In the existing HUD implementation, prefer the shared `_card`, `_label`, and `_button` helpers or extract a reusable component helper when a pattern is repeated.
