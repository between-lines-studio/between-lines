# Cy: paper-doll front and back views

Files: `cy_front.svg`, `cy_back.svg` (piece format), `cy_sheet.png` (contact sheet beside the Operations Manager; gameplay-size row on dark, and greyscale row).
Source design: none. Only the name existed, so this is a new art-team design that follows the lead's look brief. It adds no job details, personality or backstory beyond "ByteWorks office employee".

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 (art 4 px, backing 5 px) |
| Kraft backing | #B98A52 (offset translate(5 4)) |
| Skin (face, ears, hands) | #6B3F28 |
| Hair (high-top block) | #241811 |
| Hair coil texture marks | #4A3426 |
| Faded sides / nape (short hair) | #3B2B22 |
| Eyebrows | #1E1510 |
| Mouth line | #2A1A12 |
| Turtleneck body (dominant) | #7D8791 |
| Turtleneck sleeves | #717B85 |
| Knit rib lines | #6E7882 (torso), #7D8791 (on collar) |
| Roll collar | #96A1AB |
| Ribbed hem | #67717B |
| Trousers (charcoal) | #363940, crease #4E525B |
| Shoes | #2E2A28, light sole line #CFC6B8 |
| Headphones (amber shell, band) | #E8A230 |
| Headphone cup centre | #B87418 |
| Eyes | #FFF8E8 whites, #1D1410 pupils (Manager construction) |
| Cheeks | #B85A46 at 45 % opacity |

## Recognition cues
1. **Silhouette:** a tall, flat-topped high-top haircut with rounded corners. It is a square block from x=58 to x=134, topping out at y=12 (backing y=15). It is the tallest and squarest head in the cast. Ana's bun reaches y=16 but is round and off-centre, and every other head is a rounded dome. The sides fade to short hair above the ears.
2. **Accessory and colour:** amber over-ear headphones resting around the neck. In the front, the cups sit on the collarbones either side of the roll collar, and the band shows where it passes over the shoulders. In the back, the band arcs across the upper back below the roll collar.
3. **Supporting:** a slate-grey turtleneck as the dominant colour, with a ribbed roll collar and hem, over charcoal trousers. Deep brown natural skin.

Distinctness: no cap, bun, braid, curls, beard, glasses, tie or badge, and no collar points, so it is not a polo, button-up or sweater-vest shape. Slate grey (#7D8791) is a neutral grey, unlike Pip's blue-slate trousers (#5A6478) and the Director's navy. The amber (#E8A230) appears only as a small accessory. Pip's orange (#E8834A) and Dot's mustard (#C48E12) are dominant garment colours.

## Deviations
- There was no existing art to preserve.
- Copied unchanged from the Manager: the body, legs, arms, hands, shoes, ears, face ellipse, eye construction, cheek positions and mouth path, plus all backing shapes for these. Only the fills changed. The joints are therefore identical: neck (96,114), shoulders (66,120)/(126,120), hips (89,180)/(116,180).
- The Manager's belt band shape is reused as the turtleneck's ribbed hem. There is no buckle.
- Brows and the mouth use dark brown (#1E1510 / #2A1A12) instead of the ink colour, so they stay readable on deep brown skin. Their shapes are unchanged.
- **Back view collar in the `head` group:** the back roll collar is drawn in `head`, as the Manager's back collar is, so it covers the bottom of the head ellipse at the nape.
- **Headphones in `chest`:** in both views the headphones are in `chest`, so they move with the body and not the head. The back band sits just below the collar.
- **Front band:** the band runs behind the neck. In front, only short band segments over the shoulders are visible between the cups and the shoulder line, because the head covers the rest. The front view reads as headphones mainly from the two amber cups.

## Back view decisions
- No face is drawn. The hair keeps the same high-top block. Below a soft curved boundary (no stroke, so it doesn't read as a hat brim), the faded short hair covers the back of the head down to the nape (#3B2B22). A strip of skin shows above the roll collar.
- Legs and arms swap image sides as in the Manager's back view: `arm_r`/`leg_r` are on the image right. The design is symmetric, so nothing jumps sides. The headphone band spans both shoulders, matching where the front band segments disappear.

## Checks run
1. **Scripted piece-format check.** I ran a Node script (outside the repos, in the session scratchpad) on each view against the matching Manager SVG. All items passed for both views:
   - canvas 192 x 256 with viewBox 0 0 192 256
   - no `<defs>`, filter, metadata or shadow
   - backing `translate(5 4)`, ink #4A2A14 at 5, kraft #B98A52; art ink at 4
   - backing order `leg_r, leg_l, body, arm_r, arm_l, head`; art order `leg_r, leg_l, body, arm_r, arm_l, chest, head`
   - main shapes of body, both legs and both arms, and both shoes, identical to the Manager's in backing and art
   - head, ear, eye and cheek ellipses identical (11 front, 3 back)
   - `arm_r`/`leg_r` on the image left in front and the image right in back
   - soles reach y=249
   - highest point y=11 in the backing hair path, which is y=15 after the translate. The art reaches y=12, so the figure is inside the canvas.
2. **Render check.** I rendered both views with headless Chrome at 384 px wide beside the Manager's front and back. I also rendered a 96 px gameplay-size row on a dark background (#2A2420) with the Manager, Pip, Ana and the Director, plus a greyscale row. Findings:
   - The proportions, outline weight and kraft offset match the Manager.
   - The first version's hair block read as a hat, because of horizontal texture lines and, in the back view, a stroked line under the block. I revised it with rounded corners, coil-shaped texture marks and no stroked boundary, and it now reads as hair.
   - At 96 px the high-top and the amber cups and band read clearly on the dark background. The dark hair and trousers keep their edge thanks to the kraft rim.
   - In greyscale, the light-mid turtleneck separates from the dark hair and trousers, and the face stays readable.
3. **Not done:** this pass did not split the art into pieces or build it in Blender. That is the blender-technical-artist's step. I did not add Cy to `characters.json`, because the lead's brief said not to edit it.
