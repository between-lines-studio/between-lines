# Pip - paper-doll front/back (piece format)

Files: `pip_front.svg`, `pip_back.svg` (plus check sheet `pip_sheet.png`).
Built from `reference_pip_menu.svg` reorganised into the Operations Manager piece format
(backing: leg_r, leg_l, body, arm_r, arm_l, head; art: same + `chest` before head).

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 (art 4 px, backing 5 px) |
| Kraft backing | #B98A52, offset translate(5 4) |
| Skin (face, ears, hands) | #C98D62 |
| Hair (front and back) | #3A2618 (back-view strand lines #5E4030) |
| Cap crown / sleeves / polo placket / back collar | #E8834A |
| Cap brim (front) / polo body | #F2A65E |
| Cap stripe, name badge, back strap | #F5C842 |
| Polo back seams, cap panel seams, brim seen from behind | #D9773F |
| Trousers (slate) | #5A6478 |
| Shoes | #3A2414 (back heel line #5A3A22) |
| Eyes | #FFF8E8 whites, #1D1410 pupils |
| Cheeks | #E98275 at 55% opacity |
| Mouth | ink, 3.5 px |

## Recognition cues
1. Silhouette: the orange cap with its wide brim (the widest part of the head, and it stays in the back view).
2. Colour/accessory: an orange polo with darker orange sleeves and V-placket, a small yellow name badge on Pip's left chest, and slate trousers. There is no tie and no belt, so Pip reads clearly differently from the green-and-gold Manager.
3. Face: the same open eyes, cheeks and smile as the established art, on warm medium skin.

## Deviations from the reference art
Front (`pip_front.svg`). All shapes and coordinates of the art layer are taken unchanged from the reference. All colours are too, except the hair: per the asset review it is lightened one step from #2A1A10 to #3A2618, to match the revised back view.
- Dropped the contact-shadow ellipse and the `<defs>` blur filter, as the format requires (the shadow is added in 3D).
- Paths were regrouped into the pieces. The placket goes in `body`. The badge goes in `chest`, so it draws over the arms and moves with the body, like the Manager's badge. Ears, face, hair, face details and cap go in `head`. The paint order is the same as the reference.
- Backing arms: the reference used older, smaller arm backing shapes that did not match the sleeves or hands. They are replaced with the template's arm backings (sleeve plus hand per arm), so each piece has its own kraft edge and the rig pieces split cleanly.
- Backing ears: the reference had no ear backing, so the ears had no kraft edge. Ear ellipses were added to the head backing, as in the template.
- No sleeve-hem lines, belt or trouser creases were added. The reference does not have them.

Back (`pip_back.svg`), new drawing:
- Same body, limb, shoe, ear and head geometry as the front, mirrored per the template's side naming (arm_r and leg_r on the image right). The heel lines follow the Manager's back view.
- Cap from behind: a crown with panel seams, a top button, and a strap-adjuster opening that shows hair, with a yellow strap. The brim band is drawn under the head in a darker orange (#D9773F), so only its tips peek out at the sides. This keeps the silhouette the same as the front view. The crown's lower edge comes down to where the brim sat in the front view.
- Hair (revised after asset review): the first version read as solid black goggles or a visor at gameplay size and in Blender. The hair now ends in a rounded, scalloped edge at about y=81-92, lowest at the centre, so skin (#C98D62) shows at the nape down to the collar, as in ana_back.svg. Four vertical strand lines run down from the cap. Pip's hair colour (#3A2618) is now one step lighter than the original #2A1A10, in both views (front: only the hair fill changed) and in the cap-strap opening. The cap and the outer silhouette are unchanged.
- Polo back: a back collar band (in the head group, as in the Manager's back view), a shoulder yoke seam and a hem seam. There is no face and no badge (the badge is on the front only). Nothing changes sides.
- Top of the figure: y=19, against the template's 20-24. This comes from Pip's established cap, which is 1 px taller than the Manager's hair. The validator only reports it as a note, not an error.

## Checks run (output copied from the runs)
```
$ python3 paper_doll_tool.py validate pip_front.svg pip_back.svg
note: front: figure top y=19.0 (template: 20-24), head width 106.0 px
note: back: figure top y=19.0 (template: 20-24), head width 106.0 px
VALID
$ python3 paper_doll_tool.py split pip pip_front.svg pip_back.svg /tmp/pip_pieces
25 pieces, recomposition exact
$ python3 paper_doll_tool.py sheet pip_sheet.png <manager front/back> pip_front.svg pip_back.svg
wrote /home/claude/chars/pip/pip_sheet.png
```
Visual checks:
- The sheet shows the same proportions, outline weight and kraft edge as the Manager. Pip reads clearly at gameplay size, on a dark background and in greyscale.
- At 384 px, the new front looks the same as the reference except for the missing shadow.
- Re-checked after the hair fix: validate, split and sheet were re-run with the same output as above. I also looked at a separate check image (/tmp/pip_back_check.png): the back at 384 px, plus front and back at 96 px gameplay size on light, dark and greyscale. The hair now reads as a rounded head of hair with skin at the nape, not as a visor.
