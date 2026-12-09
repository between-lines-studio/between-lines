# UI design system

## Shader and material effects

Treat UI as tactile paper and office hardware first. Prefer the existing `StyleBoxFlat`, `_draw()`, and gradient construction for card edges, paper tone, tape, and pressed states. A shader is appropriate only when it adds a subtle reusable finish—such as restrained paper grain, a soft edge falloff, or a quiet warm highlight that cannot be expressed cleanly by the existing helpers. Keep the texture low contrast and static or nearly imperceptible; keep text, code, glyphs, focus rings, and button states on top and crisp.

Do not apply the world intro grade to HUD text or the whole interface by default. Avoid animated scanlines, shimmer, chromatic shifts, glossy gradients, strong bloom, and shader-only meaning. Every control must remain legible and its state identifiable without its shader effect. Check the strongest effect setting against the listed contrast requirements and at the intended display resolutions.

## Intent

The interface is ByteWorks Inc. paperwork: kraft board, cream index cards, masking tape, rubber stamps, binder clips, sticky notes, pencil/marker lettering, and manila folders. Keep the mood warm, readable, tidy, and lightly bureaucratic. Create original procedural visuals; do not copy another game's assets, characters, logos, layout, or exact palette.

For each element ask: could it exist on a cardboard office desk, can it be read from the back row, and does it help students see what the code did without lecturing?

## Tokens

| Token | Hex | Use |
|---|---|---|
| `kraft` | `#C79A5F` | boards, neutral buttons |
| `kraft_light` | `#E3C896` | highlights, paper edges |
| `kraft_dark` | `#8A5A34` | outlines, labels on cream |
| `cream` | `#FBF3DC` | cards, memos, bubbles |
| `paper_edge` | `#C9A86A` | cream card border |
| `ink` | `#2B1D10` | text on cream/kraft-light |
| `sidebar` | `#2B2219` | sidebar background |
| `sidebar_edge` | `#1A120B` | panel outline/deep shadow |
| `chalk` | `#1E3A2F` | code card background |
| `chalk_edge` | `#3F6B58` | code card border |
| `tape` | `#F5C842` | tape, highlights, title |
| `stamp_red` | `#C0392B` | rejected, run, false |
| `stamp_green` | `#2F7A3F` | approved, true, next |
| `info_blue` | `#2F6F85` | language toggle, info |

Card header colors: assign/SET `#5BA3C9` (ink); add/ADD `#4A8FC0` (ink); CHECK `#E6B84A` (ink); OTHERWISE `#E9A23B` (ink); REPEAT `#E8834A` (ink); REQUEST `#7A52B3` (cream); END `#A39276` (ink).

## Contrast reference

Normal text requires 4.5:1; large text requires 3:1. Existing verified pairs:

| Foreground on background | Ratio |
|---|---:|
| ink on cream | 14.74 |
| kraft_dark on cream | 5.28 |
| `#EFE4CF` on sidebar | 12.39 |
| `#C9B48A` on sidebar | 7.71 |
| `#A8957A` on sidebar | 5.38 |
| tape on chalk | 7.77 |
| `#9FD98A` on chalk | 7.50 |
| cream on stamp_red | 4.91 |
| cream on stamp_green | 4.77 |
| cream on info_blue | 5.08 |
| cream on `#6B5A45` | 5.97 |
| ink on `#E8834A` | 6.05 |
| cream on `#7A52B3` | 5.14 |

Known failing pairs: cream on `#4F9A59` (3.11), `#4A90A4` (3.26), `#A8875A` (3.02), `#E8834A` (2.44), and `#9B72CF` (3.32). Use the tokens/alternatives above or ink on orange. Calculate contrast for every new text/background pair before adopting it.

## Typography

Use bundled Fredoka for display, Nunito for body, and JetBrains Mono for code when available. Reuse an existing project font helper only if it exists in the current checkout; otherwise preload or assign the bundled font from the owning UI scene and preserve a system fallback. Minimums at 1280×720: titles 20 px, request titles 18 px, body 14 px, caps 12 px, code 14 px. Never use text below 12 px. Caps use +0.04 em tracking. Use no more than two weights per surface. Keep tuned 3D label sizes in the existing card/rail implementation.

## Material and layout rules

- Build procedural surfaces with `StyleBoxFlat`, `_draw()`, and gradients; no stock glossy skin.
- Raised objects use a 2 px dark outline, one soft shadow offset down 3 px, and corner radii: tags 6, buttons 9, cards 12, panels 16.
- Corrugation is 2 px lines every 6 px at 18% alpha; keep texture clear of text. Seed torn edges so they do not shimmer.
- Spacing scale: 4, 8, 12, 16, 24, 32 px. Standard gutters are 16 px.
- Sidebar baseline is 360 px at 1280×720; at 1920×1080 use 420 px and 1.15 font scale. Keep the 3D action centered in the visible area.
- Wrap text; no horizontal scrolling. If code exceeds 40% of viewport height, scroll vertically and keep the active line visible.
- Avoid pure white/black fills, hairline borders, large blurry shadows, neon glows, and decorative fonts that reduce readability.
