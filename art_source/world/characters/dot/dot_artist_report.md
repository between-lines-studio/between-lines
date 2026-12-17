# Dot - paper-doll art report

Files: `dot_front.svg`, `dot_back.svg`. New design: there was no existing art. Only the name is established; no role or backstory is implied.

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 |
| Kraft backing | #B98A52 |
| Skin (face, hands) | #F3CD98 (lighter and more golden than Manager #E8B48E, lighter than Hana #D4A06C) |
| Cheek tint | #E98275 at 50% |
| Hair | #20212A (cool black) |
| Hair sheen lines | #5C6275 |
| Headband | #E5483B |
| Cardigan body | #D9A21B (yellower and deeper than Pip #F2A65E / #E8834A) |
| Cardigan sleeves | #C48E12 |
| Cardigan ribbing, seams, back collar | #A8760C |
| Top and cardigan buttons | #FBF0D6 |
| Trousers | #4A574D |
| Trouser crease | #333E36 |
| Shoes | #2A2624 |
| Shoe welt (back) | #625A54 |
| Eyes | #FFF8E8 / #1D1410 (template construction) |

## Recognition cues
1. Silhouette: chin-length smooth bob with a full straight fringe and a slight flare at the jaw.
2. Accessory: plain red headband across the crown, at the same position in front and back.
3. Colour: open mustard cardigan over a cream top, with dark green-grey trousers.

## Deviations from the template
- No ears: the bob covers them.
- No eyebrows: the fringe covers them (Pip has none either).
- No `chest` group: nothing sits over the arms.
- The trouser waist shows in the cardigan opening. It is drawn in `body`.
- The bob is wider than the Manager's head (x 41-151 before stroke) and hangs over the shoulder tops. All of it is in `head`, so it turns with the neck joint.

## Checks run
- Script comparison with the Manager's SVGs, both views: canvas size, group names and order match (apart from the optional `chest`); the base leg, body and arm paths are identical in `art` and `backing`, so the shared joints fit; face ellipse and eye shapes match. No `<defs>`, filters, gradients or contact shadow.
- Rendered in headless Chrome and viewed beside the Manager, Hana, Pip, Ana, Ben, Bea and Moe at about 100 px figure height on light, dark and in greyscale, and beside the Manager, Hana, Pip and Ana at native size on light. Dot alone was also viewed enlarged (about 880 px). The Director was not in the sheet.
- Head group rotated 6 degrees each way about (96, 114), front and back, to check that no gap opens at the neck.

## Changes made after viewing renders
- Jaw flare reduced, fringe corners rounded.
- Dark ribbing panels replaced with seam lines so the mustard reads as the dominant colour.
- Headband ends brought in to the hair edge so it doesn't read as a cap brim; red lightened for separation from the hair in greyscale.
- Back hem smoothed.
