# Ana: paper-doll front and back views

Files: `ana_front.svg`, `ana_back.svg` (piece format), `ana_sheet.png` (contact sheet next to the Operations Manager).
Source design: `reference_ana_menu.svg`.

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 (art 4 px, backing 5 px) |
| Kraft backing | #B98A52 (offset translate(5 4)) |
| Skin (face, ears, hands) | #A86A45 |
| Hair and bun | #1D140E |
| Hair strand lines (back only) | #3A2A20 |
| Blouse body / back neckline | #D9A0C8 |
| Sleeves | #C688B4 |
| Back centre seam | #B87AA6 |
| Neck placket (front) | #F3D8E8 |
| Buttons | #8A5A34 |
| Trousers | #4A4A5A |
| Shoes | #3A2414 (heel line on the back #5A3A22) |
| Eyes | #FFF8E8 whites, #1D1410 pupils |
| Cheeks | #E98275 at 50 % opacity |

## Recognition cues
1. Silhouette: a round high bun on her own left (image right in front, image left in back), breaking the head outline. The top of the bun is the highest point of the figure (y=16).
2. Colour: a muted lilac/pink blouse with a pale V-placket and two buttons, over charcoal trousers. No other cast member wears this combination.
3. Supporting cues: near-black hair with a zig-zag fringe, and warm brown skin.

## Deviations from the reference
- **Raised waving arm (her left) lowered to neutral.** The menu art waves with her left arm raised. That breaks the neutral standing pose the brief asks for and the shared shoulder joint at (126,120). The kraft backing for that arm was also left in a down pose, so it no longer matched the art. Both arms now use the Operations Manager's arm geometry and joints, in Ana's sleeve lilac with skin hands.
- **Right arm, the spread waving hand, replaced.** The reference hand spread its fingers outward at about x=31-57. It now uses the template's closed hand at the same joint. The sleeve now keeps the template's cuff line, so it reads as a sleeve ending at the wrist. The reference had no cuff line.
- **Contact shadow ellipse and `<defs>` blur filter removed,** as the format requires (the shadow is added in 3D).
- Everything else is copied from the reference without change: head, ears, back hair, bun position (131,36) r18, fringe, eyes, cheeks, mouth, blouse body, placket, buttons, trousers, shoes, and the backing shapes for head, body and legs. The bun is kept exactly as drawn. I did not adjust it to differentiate from Hana.
- The figure top is at y=16, from the bun. The validator notes that the template's top is 20-24. I accepted this because it comes from the established reference bun and stays inside the canvas.

## Back view decisions
- The hair is a rounded cap following the front silhouette, mirrored. The bun is mirrored to (61,36), so it stays on her own left. Four faint strand lines sweep up toward the bun.
- No face is drawn. A strip of skin shows at the nape above a lilac blouse neckline band, and there is a centre back seam on the blouse.
- Legs and arms swap image sides as in the Manager template. Shoes get a heel line.
- Near the jaw, the back hair silhouette is slightly rounder and narrower than the front's mirrored hair polygon. The straight polygon looked like a boxy helmet from behind.

## Checks run
```
$ python3 paper_doll_tool.py validate ana_front.svg ana_back.svg
note: front: figure top y=16.0 (template: 20-24), head width 108.0 px
note: back: figure top y=16.0 (template: 20-24), head width 108.0 px
VALID

$ python3 paper_doll_tool.py split ana ana_front.svg ana_back.svg /tmp/ana_pieces
24 pieces, recomposition exact

$ python3 paper_doll_tool.py sheet ana_sheet.png <manager front/back> ana_front.svg ana_back.svg
wrote ana_sheet.png
```
Visual review of the sheet:
- Proportions, outline weight and kraft offset match the Manager.
- At gameplay size the bun and lilac blouse read clearly, on light and on dark.
- In greyscale, the light blouse against dark trousers and dark hair keeps the figure legible.

I also rendered the front at 384 px with `rsvg-convert` next to the reference. The face, bun and top match. Only the arms differ, as listed above.
