# UI accessibility and motion

## Access

- Color is never the only status signal; pair it with text, glyph, or shape.
- Keep text/background contrast at 4.5:1 for normal text and 3:1 for large text. See [design-system.md](design-system.md) for verified pairs.
- Tab order follows panel reading order. Focus uses a 3 px tape outline with a 2 px ink inner line. Enter/Space activates; Esc opens pause.
- Controller D-pad moves focus, A activates, B closes panels.
- Hit targets are at least 40×40 px. Do not reduce any text below 12 px.
- Provide `reduce_motion` and `large_text` (×1.2) options in pause/settings surfaces.

## Motion tokens

| Motion | Duration | Easing |
|---|---:|---|
| Stamp slam | 0.14 s in, 0.25 s out | TRANS_BACK / TRANS_QUAD |
| Card flap/hang | 0.20 s | TRANS_BACK, EASE_OUT |
| Panel tape peel | 0.18 s | TRANS_CUBIC |
| Bubble pop | 0.15 s | TRANS_BACK |
| Variable flash | 0.30 s | TRANS_SINE |

Stamp lands from scale 1.6 to 1.0 and rests at −14°. Each motion has an instant reduced-motion equivalent. Do not block input during animation, use looping decoration, or run more than one attention-grabbing animation at once.

Exception (user decision 2026-12-23, `docs/ux/level_map.md`, "Accessibility exception"): the floor directory's lift backdrop may run a gentle idle camera shake. It applies to that backdrop only, is camera-only (no 2D element moves), stays within 0.15° / 2 mm, has no flash, sound or rhythm and runs behind an opaque board, is fully off with `reduce_motion`, and pauses when the window loses focus. No other screen may cite this exception.

## Copy

Use one or two short, office-appropriate sentences. Explain what happened; do not lecture or reveal the fix. Avoid exclamation stacks, emoji in body copy, and jargon beyond the card words.
