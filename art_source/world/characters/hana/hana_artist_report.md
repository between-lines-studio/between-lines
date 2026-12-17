# Hana - paper-doll art report

Files: `hana_front.svg`, `hana_back.svg` (piece format copied from the Operations Manager template; same body, limb, joint, eye and head geometry), plus `hana_sheet.png` (contact sheet from the tool).

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 |
| Kraft backing | #B98A52 |
| Skin (face, ears, hands) | #D4A06C (medium golden; between Manager #E8B48E and Ana #A86A45, lighter and more golden than Pip #C98D62) |
| Cheek tint | #E07A6A at 45% |
| Hair and bun | #2E2330 |
| Hair strand lines / shoe welt (back) | #655266 |
| Bun rim and fringe highlight strokes | #7A6680 |
| Jacket body | #8442B4 |
| Jacket sleeves | #7438A0 |
| Lapels / back collar | #9C5CCB |
| Jacket centre line / back seam | #5A2A80 |
| Jacket buttons | #E2C06A |
| Blouse (V at neck) | #F6EEF4 |
| Trousers | #5A2B80 (one value step darker than the jacket) |
| Trouser crease | #42205E |
| Shoes | #2E2026 |
| Glasses frames | #3A1D4D |
| Eyes | #FFF8E8 / #1D1410 (template construction) |

## Recognition cues
1. Silhouette: high bun centred on top of the head (Ana's sits off to the upper right), and close, pulled-back hair with one side-swept fringe from a part on the image left. There is no hair mass behind the shoulders, while Ana's hair hangs to shoulder length.
2. Colour/outfit: deep, saturated purple suit (jacket with lighter lapels, a cream blouse V and two gold buttons, plus darker matching trousers), where Ana wears a pale lilac top and charcoal trousers.
3. Accessory: rounded-rectangle glasses with dark plum frames over the standard eyes.

## Design choices (where the brief is silent)
- Purple trousers to match the jacket, so it reads as a full suit. The trousers are slightly darker than the jacket so the jacket hem stays visible.
- Single-breasted jacket with gold buttons offset to x=101, a centre line, and no chest group (nothing needs to sit over the arms).
- Composed expression: a smaller, flatter smile and straighter brows than the Manager's.
- Back view: the bun and hair are drawn from behind, with strand lines running up to the bun. The hair ends at the nape, a lighter-purple jacket collar shows below it, and a centre seam runs down the back. There is no face and no glasses. Legs and arms are swapped exactly as in the template back.
- The bun makes the figure taller: its top is at y=8 (template 20-24). The validator reports this only as a note, and it is still inside the frame.

## Checks run
```
$ python3 paper_doll_tool.py validate hana_front.svg hana_back.svg
note: front: figure top y=8.0 (template: 20-24), head width 106.0 px
note: back: figure top y=8.0 (template: 20-24), head width 106.0 px
VALID
$ python3 paper_doll_tool.py split hana hana_front.svg hana_back.svg /tmp/hana_pieces
24 pieces, recomposition exact
$ python3 paper_doll_tool.py sheet hana_sheet.png <manager front/back> hana_front.svg hana_back.svg
wrote /home/claude/chars/hana/hana_sheet.png
```
I looked at the sheet at full size, gameplay size and in greyscale. I also put Hana next to Ana's reference at 128 px tall, in colour and in greyscale. The different bun position, fringe, hair length, glasses and suit value make them read as two people. In greyscale the jacket is a mid-dark grey that stays clearly lighter than the ink outline.

## Revision 1 (reviewer readability notes)
- Trousers are darker: #6E3896 became #5A2B80, and the crease went from #552A76 to #42205E. The jacket hem now reads as a separate value step in greyscale, and the trousers still look purple.
- Hair is lighter: #241B22 became #2E2330, and the strand lines went from #4A3A46 to #655266. I added a thin #7A6680 highlight stroke on the bun's upper-left rim (front and back) and on the left fringe edge (front only). The bun's position and size are unchanged.
- Skin changed from #C99368 to #D4A06C (lighter and more golden) to separate it from Pip's #C98D62.
- Nothing else changed.

Re-run checks:
```
$ python3 paper_doll_tool.py validate hana_front.svg hana_back.svg
note: front: figure top y=8.0 (template: 20-24), head width 106.0 px
note: back: figure top y=8.0 (template: 20-24), head width 106.0 px
VALID
$ python3 paper_doll_tool.py split hana hana_front.svg hana_back.svg /tmp/hana_pieces
24 pieces, recomposition exact
$ python3 paper_doll_tool.py sheet hana_sheet.png <manager front/back> hana_front.svg hana_back.svg
wrote /home/claude/chars/hana/hana_sheet.png
```
I looked at the new sheet and at an enlarged crop of the gameplay-size tiles on dark and in greyscale:
- In greyscale the jacket hem separates from the trousers.
- On the dark tile the bun and fringe stay visible: the highlight strokes and kraft rim pick them out.
