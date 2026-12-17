# Moe: paper-doll art report

Files: `moe_front.svg`, `moe_back.svg`.
Format: the Operations Manager piece format, with the same group names and order (front uses the optional `chest` group), outline (#4A2A14, art 4 / backing 5), kraft backing #B98A52 at translate(5 4), eye construction, skull and ears, and body, arm, leg and shoe geometry.

## Palette
| Area | Hex |
|---|---|
| Skin (head, ears, hands) | #C8A474 |
| Hair and beard | #33241D |
| Hair and beard highlight | #5C4538 |
| Overshirt body | #A63630 |
| Overshirt sleeves | #912C29 |
| Overshirt collar, cuffs, pocket | #C4584A |
| Overshirt back seams | #7A241E |
| Tee | #F3EBDA |
| Trousers / crease | #4B4A50 / #6B6A72 |
| Shoes / back heel line | #2A2220 / #54463F |
| Eyes, pupils, cheeks | Same as Manager (#FFF8E8, #1D1410, #E98275) |

## Recognition cues
1. **Silhouette:** a full, rounded dark beard that is wider than the jaw (x 47-145 at its widest control points, bottom y 131), with closely cropped hair and a full hairline.
2. **Clothing and colour:** an open brick-red overshirt over an off-white tee, with a collar, cuffs and one chest pocket on the character's left.

## Design notes
- There was no existing art. The beard, hair, overshirt, tee, trousers and skin direction came from the brief. Hex values, the pocket, cuffs, crease lines and back yoke seam are the artist's choices.
- A skin gap at the temples separates hair from beard. The first draft joined them and looked like a hood.
- The mouth is the cast's ink smile on a skin-coloured area inside the beard.
- The cheek tint is smaller and higher than the Manager's, to clear the beard line.
- The beard is in `head`, drawn over the collar. The back view shows only a sliver at each side of the jaw, so the beard is narrower there than in front.
- The pocket is front-only and is not shown in the back view.
- The back collar is in `head`, as in the Manager's back view.

## Checks run
- **Structure (script compared with the Manager):** canvas, group order and group attributes match. The base limb and body shapes are identical in every piece. Only `g`, `path`, `ellipse` and `circle` are used, so there are no defs, filters or shadow.
- **Renders (headless Chrome):** viewed beside the Manager and Director at 280 px, and beside the Manager, Director, Pip and Hana at 100 px on light, dark, terracotta and greyscale. The beard, smile and tee strip read in all of them.
- **Head tilt:** the head group (art and backing) was rotated 8 degrees each way about (96, 114) in both views. No gaps opened at the collar, and the beard stayed whole.
- **Greyscale luma:** ink 49, hair 40, skin 169, shirt 87, sleeves 74, collar 119, tee 235, trousers 75, shoes 36.

## Known limits
- Hair and beard are close to the ink value, so their outline merges with the fill at small size. The shape still reads.
- The back view has no tee strip, so on terracotta it depends on the outline for separation.
- Not compared with Dot, Ben or Bea, who were being drawn at the same time. Ana was not in the render sheet.
