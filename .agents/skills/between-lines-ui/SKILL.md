---
name: between-lines-ui
description: "Design and implement the original cardboard-office UI for BETWEEN LINES in Godot. Use for HUDs, sidebars, cards, speech bubbles, stamps, menus, feedback, accessibility, and visual verification."
---

# BETWEEN LINES — UI Skill (cardboard office)

Use this guide independently for UI work. If available, consult `between-lines-game-demo` for game rules, challenges, and office layout. This skill owns how every 2D interface surface looks, moves and reads. Write rules as tokens and specs, not taste.

## Design intent

The UI is the **paperwork of ByteWorks Inc.**: kraft board, cream index cards, masking tape, rubber stamps, binder clips, sticky notes, pencil and marker lettering, manila folders, brown packing labels. The feel is the friendly, tidy, corporate-bureaucratic puzzle mood of games like Human Resource Machine: warm, chunky, readable, with small dry jokes. **Do not copy that game's assets, characters, logos, layout or exact palette.** Everything here is original and drawn procedurally.

Three test questions for any new element:

1. Could this physically exist on an office desk made of cardboard and paper?
2. Is it readable from the back row of a classroom (live demo)?
3. Does it help the student see what the code did, without lecturing?

---

## Current baseline (what the game already does)

- Sidebar `SIDEBAR_W = 360` on the right, dark `#2b2219` panel. Built in `game.gd` with `_card(bg, border, radius)` (a `StyleBoxFlat`), `_label(text, px, color, kind)` and `_button(text, cb, color)`.
- Fonts come from `Mk.font(kind)` as `SystemFont` fallbacks (Segoe UI, Inter, Noto Sans, DejaVu; mono: Cascadia Mono, Consolas, DejaVu Sans Mono). Kinds: `sans`, `bold`, `black`, `mono`.
- Cards (`code_item.gd`): cream body `#fbf3df`, coloured header strip by kind, cardboard-brown clip, ink outline.
- Rail (`queue_rail.gd`): corrugated pinboard `#d9b27a`, numbered clips, glow behind the active card, rubber-stamp TRUE/FALSE.

Keep what works; change it only through the tokens below.

---

## Design tokens

### Surfaces

| **Token**      | **Hex**   | **Use**                              |
| -------------- | --------- | ------------------------------------ |
| `kraft`        | `#C79A5F` | main board colour, buttons (neutral) |
| `kraft_light`  | `#E3C896` | highlights, tape-free paper edges    |
| `kraft_dark`   | `#8A5A34` | outlines, shadows, labels on cream   |
| `cream`        | `#FBF3DC` | index cards, memo, speech bubbles    |
| `paper_edge`   | `#C9A86A` | border of cream cards                |
| `ink`          | `#2B1D10` | text on cream/kraft-light            |
| `sidebar`      | `#2B2219` | sidebar panel background             |
| `sidebar_edge` | `#1A120B` | panel border / deep shadow           |
| `chalk`        | `#1E3A2F` | code card background                 |
| `chalk_edge`   | `#3F6B58` | code card border                     |
| `tape`         | `#F5C842` | tape strips, highlight line, title   |

### Status

| **Token**     | **Hex**   | **Use**                     |
| ------------- | --------- | --------------------------- |
| `stamp_red`   | `#C0392B` | REJECTED, Run button, FALSE |
| `stamp_green` | `#2F7A3F` | APPROVED, TRUE, Next button |
| `info_blue`   | `#2F6F85` | language toggle, info       |

### Card header colours (by kind)

| **Kind**         | **Hex**   | **Header text** |
| ---------------- | --------- | --------------- |
| assign / SET     | `#5BA3C9` | `ink`           |
| add / ADD        | `#4A8FC0` | `ink`           |
| if / CHECK       | `#E6B84A` | `ink`           |
| else / OTHERWISE | `#E9A23B` | `ink`           |
| loop / REPEAT    | `#E8834A` | `ink`           |
| call / REQUEST   | `#7A52B3` | `cream`         |
| end / END        | `#A39276` | `ink`           |

### Verified contrast pairs (WCAG ratio, computed)

Use these as given. Normal text needs 4.5:1. Large text (at least 24 px regular or about 18.67 px bold) needs 3:1.

| **Foreground on background**       | **Ratio** | **OK for**                    |
| ---------------------------------- | --------- | ----------------------------- |
| `ink` on `cream`                   | 14.74      | all text                      |
| `kraft_dark` `#8A5A34` on `cream`  | 5.28       | labels, small caps            |
| `#EFE4CF` on `sidebar`             | 12.39      | body in sidebar               |
| `#C9B48A` on `sidebar`             | 7.71       | secondary text                |
| `#A8957A` on `sidebar`             | 5.38       | hints (smallest allowed)      |
| `tape` on `chalk`                  | 7.77       | variables strip, highlight    |
| `#9FD98A` on `chalk`               | 7.50       | card heading                  |
| `cream` on `stamp_red`             | 4.91       | Run button                    |
| `cream` on `stamp_green` `#2F7A3F` | 4.77       | Next / APPROVED               |
| `cream` on `info_blue` `#2F6F85`   | 5.08       | language toggle               |
| `cream` on `#6B5A45`               | 5.97       | neutral buttons (Step, Reset) |
| `ink` on `#E8834A`                 | 6.05       | REPEAT header                 |
| `cream` on `#7A52B3`               | 5.14       | REQUEST header                |

**Known failures in the current build — fix when touching these:**

- `cream` on `#4F9A59` is 3.11, use `stamp_green` `#2F7A3F` instead.
- `cream` on `#4A90A4` is 3.26, use `info_blue` `#2F6F85`.
- `cream` on `#A8875A` (Peek button) is 3.02, use `#7A5A38` (5.66) or switch the text to `ink` (4.88).
- `cream` on `#E8834A` is 2.44, use `ink` text on orange headers.
- `cream` on `#9B72CF` is 3.32, use `#7A52B3`. Always re-check any new pair with the WCAG formula before shipping.

---

## Typography

| **Role**         | **Face (free, ships with the game)** | **Weight** | **Min size (1280×720)**          |
| ---------------- | ------------------------------------ | ---------- | -------------------------------- |
| Display / titles | **Fredoka** (SIL OFL)                | 600–700    | 20 px title, 18 px request title |
| Body             | **Nunito** (SIL OFL)                 | 500–700    | 14 px body, 12 px labels in caps |
| Code / variables | **JetBrains Mono** (SIL OFL)         | 500        | 14 px                            |

Rules:

- Bundle the three TTFs in `res://fonts/` and load with `FontFile`; keep `Mk.font()` as the single access point and keep the SystemFont list as the fallback if a file is missing.
- Never go below 12 px anywhere; hint text is 12 px only in the lightest allowed colour pair.
- Labels in caps use letter spacing +0.04 em. No more than two weights per surface.
- 3D labels (card faces, rail numbers) stay at the sizes already tuned in `code_item.gd` / `queue_rail.gd`.

---

## Materials (procedural, no image assets)

Build everything from `StyleBoxFlat`, `_draw()` and gradients.

```
# Cream index card: rounded, ink outline, soft offset shadow
func paper_card(bg: Color, edge: Color, radius: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = edge
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.1, 0.06, 0.02, 0.45)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	return sb

```

```
# Masking tape strip: draw on top-left/top-right of a card (Control with _draw)
func _draw() -> void:
	var tape_col := Color("f5c842", 0.78)
	draw_set_transform(Vector2(18.0, 2.0), deg_to_rad(-6.0), Vector2.ONE)
	draw_rect(Rect2(-6.0, -6.0, 44.0, 16.0), tape_col)
	draw_set_transform(Vector2.ZERO)

```

- **Corrugation:** draw 2-px alternating lines (`kraft_dark` at 18 % alpha) every 6 px on kraft panels; skip it behind text.
- **Torn edge:** build a `PackedVector2Array` polygon with ±2 px random jitter (seeded per element so it does not shimmer).
- **Rubber stamp:** rounded rect border 3 px, text caps in Fredoka, rotated −14°, 0.85 alpha, ink-bleed outline by drawing the text twice offset by 1 px.
- **Outline rule:** 2 px dark ink border on every raised object; no pure black, use `sidebar_edge` or `kraft_dark`.
- **Corner radius scale:** 6 (tags), 9 (buttons), 12 (cards), 16 (title/menu panels).
- **Shadows:** one soft shadow per object, offset down 3 px, never glows.

---

## Layout system

- **Spacing scale (px):** 4, 8, 12, 16, 24, 32. Gutters are 16 px. Nothing off-scale.
- **Sidebar:** fixed 360 px at 1280×720; at 1920×1080 scale to 420 px and scale fonts by 1.15. Always keep the 3D view's action centred in the space the sidebar does not cover (the camera uses `h_offset`).
- **Panel order, top to bottom:** title row → chapter/request label → request title → Director's request card → "Your Work Queue" code card → status text → spacer → buttons → controls hint.
- **Hierarchy:** one dominant card (the Director's request on start, the code card while running); the rest recede with `sidebar` colours.
- **Buttons:** 40 px minimum height, 9 px radius, label in Nunito bold. Primary (Run) is `stamp_red`; secondary uses `#6B5A45`; Next uses `stamp_green`; language toggle uses `info_blue`.
- **Text wrapping:** `AUTOWRAP_WORD_SMART`, content width = sidebar width minus 56 px. Never allow horizontal scroll.
- **Overflow rule:** if the code card exceeds 40 % of viewport height, make it scroll vertically and keep the current line in view.

---

## Component catalogue

### 1. Request card (Director's memo)

- **Purpose:** the brief. **Anatomy:** small caps label (`kraft_dark`), body (`ink`, 15 px), "Peek at the code ▾" toggle. **Look:** `cream` index card with `paper_edge` border and a tape strip top-left.
- **States:** collapsed (default), expanded (shows code), disabled during run (dimmed to 70 %).
- **Rule:** the card states what is wanted, never the rule or the answer.

### 2. Work Queue code card

- **Purpose:** the player's queue read as code. **Look:** chalkboard `#1E3A2F`, `chalk_edge` border, chalk-white code, `tape` variables strip pinned at the bottom.
- **Current line:** full-width highlight `#F5C842` at 25 % alpha with a 4 px left bar. **Error line:** `stamp_red` bar plus a ⚠ glyph.
- **Variables strip:** `name = value` pairs in JetBrains Mono, value flashes `tape` for 0.3 s on change.
- **Language toggle:** switches code text and syntax colours only; the layout does not move.

```
var syntax := {"keyword": "#F28B82", "call": "#C792EA", "number": "#F5C842", "string": "#9FD98A", "comment": "#8FA89A"}

```

(All on `chalk` need ≥ 4.5:1; check any new colour.)

### 3. Task card (3D and HUD tag)

- **Anatomy:** cream body, coloured header strip with kind label, clip circle, face text. Hung cards turn to face the room; nested cards hang lower by `DROP`.
- **States:** on shelf, held (floating tag above, gentle sway), hung, active (yellow glow), error (red glow).
- **Rule:** the face text wraps after underscores and `(`; font size steps down for long names, never below 25 px at the card-face scale.

### 4. Rubber stamps (TRUE / FALSE / APPROVED / REJECTED)

- TRUE/APPROVED = `stamp_green`; FALSE/REJECTED = `stamp_red`. **Always pair colour with text and a glyph** (✔ / ✖) so colour-blind players are covered.
- Slam: scale 1.6 → 1.0 in 0.14 s, `TRANS_BACK`, `EASE_OUT`; leave the mark at −14°.

### 5. Divergence marker (reverse-engineering feedback)

- When Pip's run first differs from the target: the offending card gets a red outline pulse and a small sticky note (yellow `#F5C842`, 11° tilt) reading e.g. "Pip expected this to print at the desk." Short, factual, never the fix.

### 6. Evidence pieces

- **Job-log printouts:** cream paper with a punched-hole edge, monospace, pinned with a binder clip.
- **Variable board:** kraft board with cream label strip, values in marker-style Fredoka.
- **Ghost replay controls:** a small kraft remote with Play, Pause, Restart.

### 7. Speech bubbles and tags

- Bubble: `cream`, 2 px `ink` outline, tail pointing at speaker, max width 260 px, max 3 lines, 14 px Nunito bold. Pop in over 0.15 s.
- Interaction prompt: dark pill `rgba(33,22,13,0.85)` with a `tape` border and `cream` text, e.g. "[E] Unclip card 9: leave_note()". Turns red when the action is blocked (running).

### 8. Title, request-complete and pause screens

- Title: a closed kraft box lid with "BETWEEN LINES" stencil-stamped; Start is a rubber-stamped label.
- Complete: manila folder slides in, APPROVED stamp lands, one-line result, "Next request" button.
- Pause: cream clipboard centred, three big buttons (Resume, Restart request, Quit), dim the scene 40 %.

---

## Motion

| **Motion**             | **Duration**          | **Easing**                  |
| ---------------------- | --------------------- | --------------------------- |
| Stamp slam             | 0.14 s in, 0.25 s out | `TRANS_BACK` / `TRANS_QUAD` |
| Card flap / hang       | 0.20 s                | `TRANS_BACK`, `EASE_OUT`    |
| Tape peel (panel open) | 0.18 s                | `TRANS_CUBIC`               |
| Bubble pop             | 0.15 s                | `TRANS_BACK`                |
| Variable change flash  | 0.30 s                | `TRANS_SINE`                |

Rules: never block input during animation; every animation has a reduced-motion variant (instant state change); no looping decorative motion; maximum one attention-grabbing animation at a time.

---

## Feedback language

- Office-appropriate, dry, one or two short sentences. Wrong is informative and slightly funny.
- Good: "Pip sent the 12-page report to his desk. The Big Printer is not amused." Bad: "Incorrect. Remember that conditions use greater-than."
- Never include the fix or the answer. Allowed extras: replay Pip's run, re-open the evidence.
- No exclamation stacks, no emoji in body text, no jargon beyond the card words.

---

## Accessibility

- Colour is never the only signal: pair with text, glyph or shape.
- Keyboard: Tab order follows panel order; focus ring is a 3 px `tape` outline with a 2 px `ink` inner line; Enter/Space activate; Esc opens pause.
- Controller: D-pad moves focus, A activates, B closes panels.
- Minimum hit target 40×40 px. Minimum text contrast per the table above.
- Provide `reduce_motion` and `large_text` (×1.2) options in the pause panel.

---

## Do / Don't

| **Do**                                                      | **Don't**                                        |
| ----------------------------------------------------------- | ------------------------------------------------ |
| Draw paper, tape, clips, stamps with `StyleBoxFlat`/`_draw` | Use stock UI skins, glossy gradients, neon glows |
| Use only the tokens above                                   | Add new hex values without a contrast check      |
| Keep corners and shadows on the scale                       | Mix sharp and round corners in one panel         |
| One dominant card per moment                                | Put every card at equal visual weight            |
| Short dry copy                                              | Tutorial paragraphs and lectures                 |
| Pair colour with text/glyph                                 | Rely on red vs green alone                       |
| Reuse components                                            | Hand-style each button differently               |

Off-theme red flags: pure white or pure black fills, 1-px hairline borders, drop shadows with blur above 10, rounded-glass "app" look, decorative fonts that hurt readability, cluttering the sidebar with extra buttons.

---

## Godot 4.7 rules (apply always)

- Explicit types from Variant/Dictionary lookups (no `:=` on them). `lerpf()`, `absf()`, `maxf()`.
- No implicit string concatenation. No `class_name` on autoloads. GL Compatibility renderer only.
- Build UI in code through shared helpers (`_card`, `_label`, `_button`); add new components as helpers, not copy-pasted blocks.

---

## Verification workflow (do not claim done without it)

1. Run from the project root with the full Godot binary path.
2. `xvfb-run -a $G --path . -- --shot1=out.png` (add `--overview` for the whole room; `--shots=<dir>` for the scripted playthrough, run in the background — software rendering is slow).
3. Look at every screenshot: overflow, clipping, wrapping, alignment to the spacing scale, contrast, focus states, 1280×720 and 1920×1080.
4. Re-check any new colour pair with the contrast formula before keeping it.
5. Fix and re-render. Then copy files to the user's project and verify with md5.

## Scope

Stay on UI: HUD, sidebar, cards, bubbles, stamps, menus, feedback. Do not change gameplay logic, the 3D office layout, the execution engine or the two demo challenges. Original look only: no external assets, no copied visuals from other games.
