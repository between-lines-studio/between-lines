# Hana - artist report

Files: `hana_front.svg`, `hana_back.svg`. Canvas, joints, limbs, head and eyes use the Operations Manager piece format.

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 |
| Kraft backing | #B98A52 |
| Skin (face, ears, hands) | #D4A06C |
| Cheek tint (cx 72 and 120, cy 100, inside the face ink) | #E07A6A at 45% |
| Hair, fringe, bun | #2E2330 |
| Hair strand lines, shoe welt (back) | #655266 |
| Fringe highlight | #7A6680 |
| Jacket body, back panel | #8442B4 |
| Sleeves, jacket hem | #7438A0 |
| Lapels, pocket flaps, back collar | #9C5CCB |
| Back centre seam | #5A2A80 |
| Buttons | #E2C06A |
| Blouse and cuffs | #F6EEF4 |
| Trousers / crease | #5A2B80 / #42205E |
| Shoes | #2E2026 |
| Glasses | #3A1D4D |
| Eyes | #FFF8E8 / #1D1410 |

## Recognition cues
1. Silhouette: high bun centred on the head, close pulled-back hair and a side-swept fringe. Ana's bun sits to one side.
2. Colour: full purple suit with light lapels, cream blouse and gold buttons. The Director's suit is navy with a red tie.
3. Accessory: rounded-rectangle plum glasses.

## Shapes to raise
Each is one closed shape with its own `id`, listed lowest layer first.

- **Front body:** `hem_r`, `hem_l`, `blouse`, `lapel_r`, `lapel_l`, `flap_r`, `flap_l`, `button_top`, `button_bottom`
- **Back body:** `back_panel`, `hem`, `back_collar` (drawn in the head group, over the panel)
- **Arms, both views:** `cuff_r`, `cuff_l`, `hand_r`, `hand_l`
- **Legs, both views:** `shoe_r`, `shoe_l`
- **Front head:** `bun`, `hair`, `fringe`, `eye_r`, `eye_l`, `glasses`
- **Back head:** `hair`, `bun`

`blouse`, the lapels, `back_panel` and `back_collar` reach above y = 135, so keep them at about 4 mm. The flaps, buttons and hems are all below it. `jacket`, `sleeve_*` and `face` are the slab surfaces.

## Changes from the previous art
- Lapels are wider and notched, and the blouse V is slightly longer (point at y = 148, was 146).
- Added two pocket flaps, cream blouse cuffs (replacing the loose sleeve lines) and a darker hem that curves in at the front opening.
- The front opening is now an ink line down to the hem. Buttons are slightly larger (r 3.2, was 2.8) at y 156 and 167.
- The fringe is a separate shape over the hair. The hair outline is unchanged.
- The glasses are one filled shape with two lens holes, at the same size and position. The rims now join at the bridge.
- The back has a shaped centre panel and a matching hem; the centre seam stops above the hem.
- Moved the cheek blush 5 units inward on each side (cx 72 and 120, was 67 and 125; same size and colour) so it no longer crosses the face outline.
- Removed the bun rim and left fringe highlights, which sat on the ink outline.
- No new colours. The kraft backing, limbs, eyes, expression, joints and height are unchanged.

## Checks made
- Script check on both files: canvas size, group names and order, unique ids, closed raise shapes, no `<defs>` or filters, backing identical to the previous version.
- Rendered both views in Chrome beside the Operations Manager, Pip and the Director at large size, and with Ana at 76 px on light, on dark and in greyscale.
- Not checked: the 3D build or the in-game view.
