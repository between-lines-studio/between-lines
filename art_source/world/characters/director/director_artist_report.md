# Director: paper-doll art report

Files: `director_front.svg`, `director_back.svg`, plus `director_sheet.png`, the review contact sheet next to the Manager.
Format: a copy of the Operations Manager template. It has the same backing and art group order (no `chest` group), outline (#4A2A14, art 4 / backing 5), kraft backing #B98A52 offset by translate(5 4), eye construction, head ellipse, ears, and body, arm and leg geometry. No shadow, filters or defs.

## Palette
| Area | Hex |
|---|---|
| Skin (head, ears, hands) | #D9A07A |
| Scalp highlight | #EDC09A |
| Silver hair | #C3C8CF |
| Hair highlight | #E4E7EB |
| Jacket body | #3E5A8E |
| Jacket sleeves | #365288 |
| Lapels / back jacket collar | #526FA4 |
| Back centre seam | #6E8CC2 |
| Buttons | #22324F |
| Shirt (V, cuffs, back collar) | #F4F1EA |
| Shirt collar points | #FFFDF6 |
| Tie blade / knot | #D2463C / #A8322C |
| Trousers | #28426D |
| Trouser crease | #526FA3 |
| Shoes / back heel line | #2E2522 / #4A3C36 |
| Eyes, pupils, cheeks | Same as template (#FFF8E8, #1D1410, #E98275) |
| Glasses | Ink #4A2A14, stroke 3 |

## Recognition cues
1. **Silhouette:** a bald, rounded crown with broad silver tufts above the ears. The head is a smooth dome with side bumps, not the Manager's tall hair mass, so the figure top is at y=36 (Manager y=20-24). From behind it shows as a silver horseshoe fringe under a bald crown.
2. **Jacket shape:** a navy suit jacket with notched lapels, a front opening line, two buttons, hip pocket flaps and white shirt cuffs at the wrists. It replaces the Manager's plain shirt and belt.
3. **Colour and accessories:** a red tie on a white shirt, and large rounded-rectangle glasses.

## Choices where the brief was silent
- Skin #D9A07A sits between the Manager (#E8B48E) and Pip (#C98D62).
- Bald crown with silver sides, rather than full silver hair, to get the strongest silhouette difference.
- Suit was darkened one step after review (reviewer: "dark blue suit"); jacket, sleeves, lapels and trousers were shifted by the same RGB offset (-12/-14/-18). The trousers stay a step darker than the jacket, so neither merges with the brown ink in greyscale. Lighter lapels and the white shirt V add separation.
- No badge, belt or pocket square. A pocket square was tried and removed because it cluttered the lapel and blurred the cue. Hip pocket flaps are plain lines.
- The expression is neutral and friendly, with a slightly smaller smile than the Manager's. No wrinkles, moustache or other age markers.
- Back view: the horseshoe fringe stays inside the head outline. There is a white shirt collar under a navy jacket collar, as in the template's back-collar placement in `head`, and a centre seam with a short ink vent at the hem. No face, glasses or tie.

## Checks run
```
$ python3 paper_doll_tool.py validate director_front.svg director_back.svg
note: front: figure top y=36.0 (template: 20-24), head width 106.0 px
note: back: figure top y=36.0 (template: 20-24), head width 106.0 px
VALID
$ python3 paper_doll_tool.py split director director_front.svg director_back.svg /tmp/director_pieces
24 pieces, recomposition exact
$ python3 paper_doll_tool.py sheet director_sheet.png <manager front/back> director_front.svg director_back.svg
wrote director_sheet.png
```
The figure-top note is expected because the bald dome sits lower than the Manager's hair. Head width matches the template.
Greyscale luma (0.299R+0.587G+0.114B): outline #4A2A14 = 49, jacket 88, sleeves 80, lapels 108, trousers 63.
The trousers are the closest to the outline; at gameplay size the outline still separates them, helped by the lighter crease lines.
Sheet review (re-run after the darkening): proportions, outline and kraft edge match the Manager. The design reads at gameplay size, on the dark tile and in greyscale: the suit stays clearly lighter than the outline, and the tie, glasses and silver sides stay legible.
