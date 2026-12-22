# Quinn: paper-doll art report

Files: `quinn_front.svg`, `quinn_back.svg`, `quinn_contact_sheet.png` (Quinn front and back beside the Manager, plus a 120 px row with Director, Ben, Hana and Ana on light, dark and greyscale).
Format: the Operations Manager piece format, with the same group names and order, the same group attributes (outline #4A2A14, art 4 / backing 5, kraft #B98A52 at translate(5 4)), the same eye construction, skull and ears, and the same body, arm, hand, leg and shoe geometry. The optional `chest` group is not used: the bow tie sits on the axis, clear of the arms, so it lives in `body`.

## Palette
| Area | Hex |
|---|---|
| Skin (head, ears, hands) | #F2C4B0 |
| Hair (platinum blond) | #EEE3BF |
| Hair strand shadow / highlight | #C9B686 / #FFF9E6 |
| Blazer body | #BFEBDC |
| Blazer sleeves | #A9E0CD |
| Lapels, back collar, back seam | #8FCFBA |
| Pocket-flap lines | #7FC2AC |
| Buttons | #6FB39C |
| Shirt (V, collar points, cuffs) | #FAFAF4 |
| Bow tie | #242024 |
| Trousers / crease | #8A8D92 / #6E7176 |
| Shoes / back heel line | #3B3436 / #5C5456 |
| Eyes, pupils, cheeks | Same as Manager (#FFF8E8, #1D1410, #E98275 at .45) |

The mint is hue about 160 degrees against the Manager's pale green at about 85 degrees, and it is slightly lighter (luma 220 against 216).

## Recognition cues
1. **Silhouette:** a long platinum fringe swept from a part on the character's left across the forehead to the character's right, where it falls over the upper ear and extends the head outline past the skull (tip at about x 50, y 91 front). The character's left side and the back are short and close to the skull.
2. **Colour and accessory:** a mint-green blazer with darker notched lapels, a white shirt V and a black bow tie under the chin.

## Design notes
- There was no existing art. The look comes from the art-team brief. The exact shapes and hexes are the artist's choices: lapel notch, two buttons, pocket-flap lines, white shirt cuffs at the sleeve ends, and the back vent.
- Brows stay ink, as on the rest of the cast, so the face reads against the light hair.
- Backing `head` replaces the Manager's hair backing shape with Quinn's hair outline, so the kraft edge follows the fringe tip. Ears and skull backing are unchanged.
- The back view mirrors the fringe volume to image right (the character's right). Strands sweep the same way, and the nape is short (hair bottom at y 98). The face and bow tie are omitted. The back collar is mint and sits in `head`, as in the Manager's back view.
- First render fix: the fringe tip was lengthened by about 4 px and the bow tie lowered 2 px, so less of it is hidden by the chin.

## Checks run
- **Structure (node script compared with the Manager SVGs):** canvas 192 × 256 with the matching viewBox. Backing ids `leg_r, leg_l, body, arm_r, arm_l, head` and art ids `leg_r, leg_l, body, arm_r, arm_l, head` match the reference order (no `chest`). Opening `<g>` attributes for backing and art are identical to the reference. Every limb and body backing path is identical. Base art shapes for body, sleeves, hands, trousers and shoes are identical. Ears and skull are identical. In the front view, eye whites, pupils and highlights are identical. Elements used: `svg, g, path, ellipse, circle, rect`. There are no `<defs>`, filters, masks, gradients, images or contact shadow.
- **Sides:** back view `leg_r`/`arm_r` use the Manager's image-right geometry, and `leg_l`/`arm_l` the image-left. The fringe volume is on image left in front and image right in back, so it stays on the character's right.
- **Joints and axis:** these are inherited unchanged from the Manager geometry: neck (96, 114), shoulders (66, 120) / (126, 120), hips (89, 180) / (116, 180), axis x = 96 (bow tie, shirt V and buttons centred on it), soles at y 249.
- **Renders (headless Chrome, SVG in `<img>`):** at 288 px wide beside the Manager front and back, and at 120 px tall beside the Manager, Director, Ben, Hana and Ana on warm light (#F3E6D0), dark (#2B2A33) and a CSS greyscale row. The fringe, bow tie and mint blazer read at 120 px on both backgrounds, and the kraft edge and outline match the Manager.
- **Greyscale luma:** ink 49, skin 207, hair 226, hair shadow 182, blazer 220, sleeves 205, lapels 185, shirt 249, bow tie 34, trousers 141, shoes 54.

## Known limits
- Hair, skin and blazer are all light values (207 to 226), so in greyscale the upper figure depends on the ink outline and the hair strand lines for separation. The bow tie and grey trousers give the darkest accents.
- Head tilt about the neck joint was not tested.
- Not compared with Cy, Cole, Sol, Rae or Wes, who were being drawn at the same time, or with Pip, Bea, Dot or Moe on the sheet. Those were checked only against the brief's descriptions.
